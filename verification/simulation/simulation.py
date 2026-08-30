import os
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

CPU_LOAD = 0
CPU_STORE = 1
CPU_AMO_ADD = 6
MEM_WRITE_BACK = 0
MEM_UNCACHEABLE = 1


LINE_STATES = {
    0: "I",
    1: "E",
    2: "S",
    3: "M",
    4: "IS",
    5: "IM",
    6: "SM",
}

BUS_LOCK_STATES = {
    0: "idle",
    1: "snoop request low line",
    2: "wait for low-line snoop",
    3: "snoop request high line",
    4: "wait for high-line snoop",
    5: "read request low line",
    6: "wait for low line",
    7: "read request high line",
    8: "wait for high line",
    9: "write low line",
    10: "write high line",
    11: "response",
}


class CPURequest:
    def __init__(self, client, address, request_id, operation=CPU_LOAD,
                 write_data=0, memory_type=MEM_WRITE_BACK, size=3,
                 compare_data=0, write_strobe=0xFF):

        self.client = client
        self.address = address
        self.request_id = request_id
        self.operation = operation
        self.write_data = write_data
        self.memory_type = memory_type
        self.size = size
        self.compare_data = compare_data
        self.write_strobe = write_strobe

    def __str__(self):
        return (f"CPURequest(client={self.client}, id={self.request_id}, "
                f"op={self.operation}, address=0x{self.address:x}, "
                f"write_data=0x{self.write_data:x})")


class CPUResponse:
    def __init__(self, request_id, read_data, atomic_success):
        self.request_id = request_id
        self.read_data = read_data
        self.atomic_success = atomic_success

    def __str__(self):
        return (f"CPUResponse(id={self.request_id}, "
                f"read_data=0x{self.read_data:x}, "
                f"atomic_success={self.atomic_success})")


class TransactionResult:
    def __init__(self, request, response, cycles, trace):
        self.request = request
        self.response = response
        self.cycles = cycles
        self.trace = trace

    def print(self):
        print(f"\n{self.request}")
        print("Path:")
        for cycle, state in self.trace:
            print(f"  cycle {cycle:4d}: {state}")
        print(f"Latency: {self.cycles} cycles")
        print(self.response)


class TransactionFactory:
    next_id = 0

    @staticmethod
    def hex_value(text):
        return int(text, 16)

    @classmethod
    def make(cls, command):
        words = command.split()
        if not words:
            return None

        operation = words[0].lower()
        if operation == "load" and len(words) == 3:
            request = CPURequest(int(words[1]), cls.hex_value(words[2]),
                                 cls.next_id, CPU_LOAD)
        elif operation == "store" and len(words) == 4:
            request = CPURequest(int(words[1]), cls.hex_value(words[2]),
                                 cls.next_id, CPU_STORE,
                                 cls.hex_value(words[3]))
        elif operation == "amo_add" and len(words) == 4:
            request = CPURequest(int(words[1]), cls.hex_value(words[2]),
                                 cls.next_id, CPU_AMO_ADD,
                                 cls.hex_value(words[3]))
        elif operation == "amo_add_uc" and len(words) == 4:
            request = CPURequest(int(words[1]), cls.hex_value(words[2]),
                                 cls.next_id, CPU_AMO_ADD,
                                 cls.hex_value(words[3]), MEM_UNCACHEABLE)
        else:
            raise ValueError("use: load CLIENT ADDRESS | "
                             "store CLIENT ADDRESS DATA | "
                             "amo_add CLIENT ADDRESS DATA | "
                             "amo_add_uc CLIENT ADDRESS DATA")

        if request.client not in (0, 1):
            raise ValueError("CLIENT must be 0 or 1")
        cls.next_id = (cls.next_id + 1) & 0xFF
        return request


class MemorySubsystem:
    def __init__(self, dut):
        self.dut = dut
        self.cycle = 0
        self.rtl_impl = os.environ.get("RTL_IMPL", "rtl")

    def signal(self, client, name):
        inputs = {"addr", "id", "op", "mem_type", "size", "wdata",
                  "compare_data", "wstrb", "valid", "rsp_ready"}
        prefix = "i" if name in inputs else "o"
        return getattr(self.dut, f"{prefix}_cpu{client}_{name}")

    async def tick(self):
        await RisingEdge(self.dut.i_clk)
        self.cycle += 1

    async def reset(self):
        self.dut.i_rst_n.value = 0
        for client in range(2):
            self.signal(client, "valid").value = 0
            self.signal(client, "rsp_ready").value = 1
        for _ in range(4):
            await self.tick()
        self.dut.i_rst_n.value = 1

    def read_internal(self, path):
        handle = self.dut
        try:
            for part in path.split("."):
                if "[" in part:
                    name, indexes = part.split("[", 1)
                    handle = getattr(handle, name)
                    for index in indexes.rstrip("]").split("]["):
                        handle = handle[int(index)]
                else:
                    handle = getattr(handle, part)
            return int(handle.value)
        except (AttributeError, KeyError, ValueError):
            return 0

    def active_path(self, client):
        if self.rtl_impl == "anvil":
            return self.active_path_anvil(client)

        cache = f"dut.g_cache[{client}].u_cache"
        active = []

        def add(valid_path, label, state_path=None):
            if not self.read_internal(valid_path):
                return
            if state_path:
                state = LINE_STATES.get(self.read_internal(state_path), "?")
                label += f" [line={state}]"
            active.append(label)

        add(f"{cache}.p0_s1_VALID", "cache.p0.s1 request",
            f"{cache}.p0_s1_line_state")
        add(f"{cache}.p0_s2_VALID", "cache.p0.s2 lookup",
            f"{cache}.p0_s2_line_state")
        add(f"{cache}.p0_s3_VALID", "cache.p0.s3 hit/miss",
            f"{cache}.p0_s3_line_state")
        add(f"{cache}.p1B_s1_VALID", "cache.p1B MSHR drain")
        add(f"{cache}.p2_s1_VALID[0]", "cache.p2.s1 memory response")
        add(f"{cache}.p2_s2_VALID[0]", "cache.p2.s2 refill")
        add(f"{cache}.p3_s1_VALID", "cache.p3.s1 snoop",
            f"{cache}.p3_s1_state")

        if self.read_internal(f"{cache}.p3_s2_VALID"):
            current = LINE_STATES.get(
                self.read_internal(f"{cache}.p3_s2_state"), "?")
            next_state = LINE_STATES.get(
                self.read_internal(f"{cache}.p3_s2_next_state"), "?")
            active.append(
                f"cache.p3.s2 snoop response [line={current}->{next_state}]")

        add(f"{cache}.p4_s1_VALID", "cache.p4 coherence response")
        add(f"{cache}.p6_s1_VALID", "cache.p6 CPU response")

        if self.read_internal("dut.u_directory.p0_s1_VALID"):
            hit = self.read_internal("dut.u_directory.p0_s1_hit")
            snoop = self.read_internal("dut.u_directory.p0_s1_needs_snoop")
            active.append(f"directory.p0.s1 lookup [hit={hit}, snoop={snoop}]")
        add("dut.u_directory.p0_s2_VALID", "directory.p0.s2 direct grant")
        add("dut.u_directory.p0_s3_VALID", "directory.p0.s3 snoop")
        add("dut.u_directory.p0_s4_VALID", "directory.p0.s4 wait ack")
        add("dut.u_directory.p0_s5_VALID", "directory.p0.s5 snoop grant")

        if self.read_internal("o_scoreboard_duplicate"):
            active.append("directory scoreboard duplicate line reservation")
        if self.read_internal("o_directory_exclusive_violation"):
            active.append("directory exclusive-owner violation")
        if self.read_internal("o_bad_snoop_ack_completed"):
            active.append("directory accepted non-matching snoop ACK")
        if self.read_internal("o_stalled_output_changed"):
            active.append("stalled directory output changed")

        bus_lock_state = self.read_internal("dut.u_directory.s_this")
        if bus_lock_state:
            active.append(
                f"directory bus lock [{BUS_LOCK_STATES.get(bus_lock_state, '?')}]")

        return ", ".join(active) if active else "waiting"

    def active_path_anvil(self, client):
        """Report generated-Anvil channel activity, not SV pipeline stages.

        The generated design deliberately has no ``g_cache``/``u_directory``
        hierarchy.  Its useful observable progress points are the generated
        channel valid signals at the cache-system boundary.
        """
        prefix = f"dut._cpu{client}"
        active = []

        def add(path, label):
            if self.read_internal(path):
                active.append(label)

        add(f"{prefix}_cache_req_valid", "Anvil top -> cache request")
        add(f"dut._directory{client}_req_valid",
            "Anvil cache -> directory coherence request")
        add(f"dut._directory{client}_snoop_valid",
            "Anvil directory -> cache snoop")
        add(f"dut._directory{client}_snoop_rsp_valid",
            "Anvil cache -> directory snoop acknowledgement")
        add(f"dut._directory{client}_rsp_valid",
            "Anvil directory -> cache grant")
        add(f"{prefix}_cache_rsp_valid", "Anvil cache -> top CPU response")

        if self.read_internal(f"dut.cpu{client}_pending_q"):
            active.append("Anvil top pending same-line request")
        elif self.read_internal(f"dut.cpu{client}_active_q"):
            active.append("Anvil cache transaction active")

        return ", ".join(active) if active else "waiting"

    def cache_line_states(self, address):
        """Return the MESI state of *address* in both SV caches.

        The trace previously showed only the pipeline stage currently active.
        Looking up the requested line in the cache metadata lets it also show
        coherence transitions such as ``c0=M, c1=I`` to ``c0=I, c1=S``.
        """
        if self.rtl_impl == "anvil":
            return None

        # cache_pkg.sv: 64-byte lines, 64 sets, and four ways.
        line_bytes = 64
        num_sets = 64
        num_ways = 4
        set_index = (address // line_bytes) % num_sets
        tag = address // (line_bytes * num_sets)
        states = []

        for client in range(2):
            cache = f"dut.g_cache[{client}].u_cache"
            state = "I"
            for way in range(num_ways):
                meta = f"{cache}.r_cache_meta[{set_index}][{way}]"
                # Verilator exports the packed cache_meta_t as one 59-bit
                # vector: valid | tag[51:0] | state[3:0] | rrpv[1:0].
                value = self.read_internal(meta)
                valid = (value >> 58) & 1
                meta_tag = (value >> 6) & ((1 << 52) - 1)
                if valid and meta_tag == tag:
                    state = LINE_STATES.get((value >> 2) & 0xf, "?")
                    break
            states.append(f"c{client}={state}")
        return ", ".join(states)

    def trace_state(self, request):
        path = self.active_path(request.client)
        line_states = self.cache_line_states(request.address)
        if line_states is None:
            return path
        return f"{path}; cache-line states [{line_states}]"

    def accepted_trace(self, request):
        line_states = self.cache_line_states(request.address)
        if line_states is None:
            return "CPU request accepted"
        return f"CPU request accepted; cache-line states [{line_states}]"

    def drive_request(self, request, valid):
        client = request.client
        values = {"addr": request.address, "id": request.request_id,
                  "op": request.operation, "mem_type": request.memory_type,
                  "size": request.size, "wdata": request.write_data,
                  "compare_data": request.compare_data,
                  "wstrb": request.write_strobe}
        for name, value in values.items():
            self.signal(client, name).value = value
        self.signal(client, "valid").value = valid

    async def send_batch(self, requests):
        for client in range(2):
            self.signal(client, "valid").value = 0
        while any(self.signal(client, "rsp_valid").value
                  for client in range(2)):
            await self.tick()

        pending = list(requests)
        active = None
        outstanding = {}
        completed = {}
        wait_start = self.cycle

        while pending or active or outstanding:
            if active is None and pending:
                active = pending.pop(0)
                self.drive_request(active, 1)

            await self.tick()

            if active is not None and self.signal(active.client, "ready").value:
                key = (active.client, active.request_id)
                outstanding[key] = {
                    "request": active,
                    "start": self.cycle,
                    "trace": [(0, self.accepted_trace(active))],
                    "previous": None,
                }
                self.signal(active.client, "valid").value = 0
                active = None
                wait_start = self.cycle

            for item in outstanding.values():
                state = self.trace_state(item["request"])
                if state != item["previous"]:
                    item["trace"].append((self.cycle - item["start"], state))
                    item["previous"] = state

            for client in range(2):
                if not self.signal(client, "rsp_valid").value:
                    continue
                request_id = int(self.signal(client, "rsp_id").value)
                key = (client, request_id)
                if key not in outstanding:
                    continue
                item = outstanding.pop(key)
                response = CPUResponse(
                    request_id,
                    int(self.signal(client, "rdata").value),
                    bool(self.signal(client, "atomic_success").value))
                completed[key] = TransactionResult(
                    item["request"], response,
                    self.cycle - item["start"], item["trace"])
                wait_start = self.cycle

            if self.cycle - wait_start >= 1000:
                trace = "; ".join(
                    f"id={item['request'].request_id}: {item['trace']}"
                    for item in outstanding.values())
                raise TimeoutError(
                    f"timed out waiting for response; "
                    f"trace: {trace or 'no request handshake'}")

        return [completed[(request.client, request.request_id)]
                for request in requests]

    async def send(self, request):
        return (await self.send_batch([request]))[0]

    async def send_same_cycle(self, requests):
        if len(requests) > 2 or len({request.client for request in requests}) != len(requests):
            raise ValueError("& needs at most one request per client")
        for client in range(2):
            self.signal(client, "valid").value = 0
        while any(self.signal(client, "rsp_valid").value for client in range(2)):
            await self.tick()

        outstanding = {}
        completed = {}
        accepted = set()
        start_cycle = self.cycle
        wait_start = self.cycle
        completed_count = 0
        for request in requests:
            self.drive_request(request, 1)

        while len(completed) < len(requests):
            await self.tick()
            for request in requests:
                key = (request.client, request.request_id)
                if key not in accepted and self.signal(request.client, "ready").value:
                    accepted.add(key)
                    outstanding[key] = {
                        "request": request,
                        "start": self.cycle,
                        "trace": [(0, self.accepted_trace(request))],
                        "previous": None,
                    }
                    self.signal(request.client, "valid").value = 0
            for item in outstanding.values():
                state = self.trace_state(item["request"])
                if state != item["previous"]:
                    item["trace"].append((self.cycle - item["start"], state))
                    item["previous"] = state
            for client in range(2):
                if not self.signal(client, "rsp_valid").value:
                    continue
                key = (client, int(self.signal(client, "rsp_id").value))
                if key in outstanding:
                    item = outstanding.pop(key)
                    completed[key] = TransactionResult(
                        item["request"],
                        CPUResponse(key[1], int(self.signal(client, "rdata").value),
                                    bool(self.signal(client, "atomic_success").value)),
                        self.cycle - start_cycle, item["trace"])
            if len(completed) != completed_count:
                completed_count = len(completed)
                wait_start = self.cycle
            if self.cycle - wait_start >= 1000:
                trace = "; ".join(
                    f"id={item['request'].request_id}: "
                    f"{item['trace']}" for item in outstanding.values())
                raise TimeoutError(
                    f"timed out waiting for concurrent responses "
                    f"({len(completed)}/{len(requests)} completed); "
                    f"trace: {trace or 'no request handshake'}")
        return [completed[(request.client, request.request_id)] for request in requests]


async def interactive(sim):
    print("Commands:")
    print("  load CLIENT HEX_ADDRESS")
    print("  store CLIENT HEX_ADDRESS HEX_DATA")
    print("  amo_add CLIENT HEX_ADDRESS HEX_DATA")
    print("  amo_add_uc CLIENT HEX_ADDRESS HEX_DATA")
    print("  use '&' between two requests to launch them in the same cycle")
    print("  quit")
    while True:
        command = input("mem> ").strip()
        if command in {"quit", "exit"}:
            return
        try:
            for group in (part.strip() for part in command.split(";") if part.strip()):
                requests = [TransactionFactory.make(part.strip())
                            for part in group.split("&") if part.strip()]
                sender = sim.send_same_cycle if len(requests) > 1 else sim.send_batch
                for result in await sender(requests):
                    result.print()
        except (ValueError, TimeoutError) as error:
            print(f"error: {error}")


async def regression(sim):
    async def run(name, commands, expected):
        await sim.reset()
        results = await sim.send_batch(
            [TransactionFactory.make(command) for command in commands])
        for index, value in expected.items():
            actual = results[index].response.read_data
            assert actual == value, (
                f"{name}: {commands[index]} expected 0x{value:x}, "
                f"got 0x{actual:x}")
        print(f"PASS: {name}")

    await run("cold miss/hit",
              ["load 0 0x100", "store 0 0x100 0x10", "load 0 0x100"],
              {2: 0x10})
    await run("false sharing",
              ["store 0 0x900 0x11", "store 1 0x908 0x22",
               "store 0 0x900 0x33", "store 1 0x908 0x44",
               "load 0 0x900", "load 0 0x908"],
              {4: 0x33, 5: 0x44})
    await run("read sharing",
              ["store 0 0x200 0x22", "load 1 0x200", "load 0 0x200"],
              {1: 0x22, 2: 0x22})
    await run("stale sharer invalidation",
              ["load 1 0x2f2d", "store 0 0x2f3b 0x12345678",
               "load 0 0x2f3b"],
              {2: 0x12345678})
    await run("clean owner eviction",
              ["load 1 0x2f2d", "load 1 0x3f00", "load 1 0x4f00",
               "load 1 0x5f00", "load 1 0x6f00",
               "store 0 0x2f3b 0x12345678", "load 0 0x2f3b"],
              {6: 0x12345678})
    await run("ownership transfer",
              ["store 0 0x300 0x33", "store 1 0x300 0x44",
               "load 0 0x300", "load 1 0x300"],
              {2: 0x44, 3: 0x44})

    if os.environ.get("RTL_IMPL", "rtl") != "anvil":
        await run("atomic hit",
                  ["store 0 0x400 0x10", "amo_add 0 0x400 0x5",
                   "load 0 0x400"],
                  {1: 0x10, 2: 0x15})
        await run("atomic upgrade",
                  ["store 0 0x500 0x10", "load 1 0x500",
                   "amo_add 1 0x500 0x5", "load 0 0x500",
                   "load 1 0x500"],
                  {1: 0x10, 2: 0x10, 3: 0x15, 4: 0x15})
        await run("atomic ownership transfer",
                  ["store 0 0x600 0x20", "amo_add 1 0x600 0x3",
                   "load 0 0x600", "load 1 0x600"],
                  {1: 0x20, 2: 0x23, 3: 0x23})
    await run("dirty eviction",
              ["store 0 0x0000 0x10", "store 0 0x1000 0x11",
               "store 0 0x2000 0x12", "store 0 0x3000 0x13",
               "store 0 0x4000 0x14", "load 0 0x0000"],
              {5: 0x10})
    await sim.reset()
    results = []
    for command in ["store 1 0x2b40 0x21", "store 1 0xab40 0x22",
                    "store 1 0x3b40 0x23",
                    "store 1 0xdb40 0x4800000000000024",
                    "load 1 0x9b62", "load 0 0xdb47"]:
        results.append(await sim.send(TransactionFactory.make(command)))
    assert results[-1].response.read_data == 0x48
    print("PASS: offset dirty eviction")
    if os.environ.get("RTL_IMPL", "rtl") != "anvil":
        await run("misaligned cacheable atomic",
                  ["store 0 0x700 0x10", "amo_add 1 0x73c 0x2",
                   "load 0 0x700"],
                  {1: 0x1d00000000, 2: 0x10})

        await sim.reset()
        results = await sim.send_batch([
            TransactionFactory.make("amo_add_uc 0 0x800 0x5"),
            TransactionFactory.make("amo_add_uc 1 0x800 0x3")])
        assert results[0].response.read_data == 0x20
        assert results[1].response.read_data == 0x25
        print("PASS: aligned uncacheable atomic")
    else:
        print("SKIP: atomics and bus locks are outside the Anvil port")


@cocotb.test()
async def run_simulation(dut):
    cocotb.start_soon(Clock(dut.i_clk, 10, unit="ns").start())
    sim = MemorySubsystem(dut)
    await sim.reset()
    if os.environ.get("SIM_REGRESSION") != "1":
        await interactive(sim)
    else:
        await regression(sim)
