import core_pkg::*;
import cache_pkg::*;
import interface_pkg::*;
import coherency_pkg::*;

module cache_anvil_adapter (
    input  logic     i_clk,
    input  logic     i_rst_n,
    input  cpu_req_t i_cpu_req       [NUM_CACHES-1:0],
    input  logic     i_cpu_req_valid [NUM_CACHES-1:0],
    output logic     o_cpu_req_ready [NUM_CACHES-1:0],
    output cpu_rsp_t o_cpu_rsp       [NUM_CACHES-1:0],
    output logic     o_cpu_rsp_valid [NUM_CACHES-1:0],
    input  logic     i_cpu_rsp_ready [NUM_CACHES-1:0]
);
    logic [144:0]               anvil_req       [NUM_CACHES-1:0];
    logic                       anvil_req_valid [NUM_CACHES-1:0];
    logic                       anvil_req_ready [NUM_CACHES-1:0];
    logic [71:0]                anvil_rsp       [NUM_CACHES-1:0];
    logic                       anvil_rsp_valid [NUM_CACHES-1:0];
    logic                       anvil_rsp_ready [NUM_CACHES-1:0];
    logic                       outstanding_q   [NUM_CACHES-1:0];
    logic                       reject_valid_q  [NUM_CACHES-1:0];
    logic   [CPU_REQ_ID_W-1:0]  reject_id_q     [NUM_CACHES-1:0];
    logic                       supported       [NUM_CACHES-1:0];
    logic                       request_fire    [NUM_CACHES-1:0];

    always_comb begin
        for (int i = 0; i < NUM_CACHES; i++) begin
            supported[i] = (i_cpu_req[i].mem_type == MEM_WB) &&
                           ((i_cpu_req[i].op == CPU_LOAD) ||
                            (i_cpu_req[i].op == CPU_STORE));
            anvil_req[i] = {i_cpu_req[i].addr, i_cpu_req[i].id,
                            i_cpu_req[i].op[0],
                            i_cpu_req[i].wdata << (8 * i_cpu_req[i].addr[2:0]),
                            i_cpu_req[i].wstrb << i_cpu_req[i].addr[2:0]};
            anvil_req_valid[i] = i_cpu_req_valid[i] && supported[i] &&
                                 !outstanding_q[i] && !reject_valid_q[i];
            o_cpu_req_ready[i] = !outstanding_q[i] && !reject_valid_q[i] &&
                                 (!supported[i] || anvil_req_ready[i]);
            request_fire[i] = i_cpu_req_valid[i] && o_cpu_req_ready[i];
            o_cpu_rsp_valid[i] = reject_valid_q[i] || anvil_rsp_valid[i];
            o_cpu_rsp[i].id = reject_valid_q[i] ?
                reject_id_q[i] : anvil_rsp[i][71:64];
            o_cpu_rsp[i].rdata = reject_valid_q[i] ?
                64'd0 : anvil_rsp[i][63:0];
            o_cpu_rsp[i].atomic_success = !reject_valid_q[i];
            anvil_rsp_ready[i] = i_cpu_rsp_ready[i] && !reject_valid_q[i];
        end
    end

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            for (int i = 0; i < NUM_CACHES; i++) begin
                outstanding_q[i]  <= 1'b0;
                reject_valid_q[i] <= 1'b0;
                reject_id_q[i]    <= '0;
            end
        end else begin
            for (int i = 0; i < NUM_CACHES; i++) begin
                if (anvil_rsp_valid[i] && anvil_rsp_ready[i])
                    outstanding_q[i] <= 1'b0;
                if (reject_valid_q[i] && i_cpu_rsp_ready[i])
                    reject_valid_q[i] <= 1'b0;
                if (request_fire[i]) begin
                    outstanding_q[i]  <= supported[i];
                    reject_valid_q[i] <= !supported[i];
                    reject_id_q[i]    <= i_cpu_req[i].id;
                end
            end
        end
    end

    cache_system dut (
        .clk_i           (i_clk),
        .rst_ni          (i_rst_n),
        ._cpu0_req_ack   (anvil_req_ready[0]),
        ._cpu0_req_valid (anvil_req_valid[0]),
        ._cpu0_req_0     (anvil_req[0]),
        ._cpu0_rsp_ack   (anvil_rsp_ready[0]),
        ._cpu0_rsp_valid (anvil_rsp_valid[0]),
        ._cpu0_rsp_0     (anvil_rsp[0]),
        ._cpu1_req_ack   (anvil_req_ready[1]),
        ._cpu1_req_valid (anvil_req_valid[1]),
        ._cpu1_req_0     (anvil_req[1]),
        ._cpu1_rsp_ack   (anvil_rsp_ready[1]),
        ._cpu1_rsp_valid (anvil_rsp_valid[1]),
        ._cpu1_rsp_0     (anvil_rsp[1])
    );
endmodule
