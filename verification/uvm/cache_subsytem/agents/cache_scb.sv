import uvm_pkg::*;
`include "uvm_macros.svh"

import core_pkg::*;
import cache_pkg::*;
import coherency_pkg::*;

class cache_scb extends uvm_scoreboard;

    `uvm_component_utils(cache_scb)

    uvm_analysis_imp #(cache_txn, cache_scb) response_export;

    bit [7:0] model [longint unsigned];
    int unsigned rejected_count;

    function new(string name = "cache_scb", uvm_component parent = null);
        super.new(name, parent);
        response_export = new("response_export", this);
    endfunction

    /*
     * Read model
     *
     * match main_memory init: each line starts as its line index
     * TODO: do proper thing like assume stale data
     */
    function automatic bit [7:0] initial_memory_byte(
        bit [PHY_ADDR_W-1:0] addr
    );
        bit [PHY_ADDR_W-1:0] line_index;

        line_index = addr >> BYTE_OFFSET_W;
        return line_index >> (addr[BYTE_OFFSET_W-1:0] * 8);
    endfunction

    function automatic bit [XLEN-1:0] model_read(bit [PHY_ADDR_W-1:0] addr);
        bit [XLEN-1:0] data = '0;

        for (int byte_id = 0; byte_id < XLEN/8; byte_id++)
            data[byte_id*8 +: 8] = model.exists(addr + byte_id) ? model[addr + byte_id] :
                                  initial_memory_byte(addr + byte_id);

        return data;
    endfunction

    /*
     * Write golden model
     *
     */
    function automatic void model_write(
        bit [PHY_ADDR_W-1:0] addr,
        bit [XLEN-1:0]       data,
        bit [XLEN/8-1:0]     wstrb
    );
        for (int byte_id = 0; byte_id < XLEN/8; byte_id++)
            if (wstrb[byte_id])
                model[addr + byte_id] = data[byte_id*8 +: 8];
    endfunction

    /*
     * Read response
     *
     */
    function void check_read(cache_txn txn);
        bit [XLEN-1:0] expected = model_read(txn.addr);
        bit mismatch = 1'b0;

        for (int byte_id = 0; byte_id < (1 << txn.size); byte_id++)
            mismatch |= txn.rdata[byte_id*8 +: 8] !== expected[byte_id*8 +: 8];

        if (mismatch)
            `uvm_error("CACHE_SCB", $sformatf(
                "cache%0d read mismatch addr=%h op=%s mem=%s size=%0d wstrb=%h expected=%h actual=%h",
                txn.cache_id, txn.addr, txn.op.name(), txn.mem_type.name(),
                txn.size, txn.wstrb, expected, txn.rdata))
    endfunction

    /*
     * Atomic response
     */
    function void check_atomic(cache_txn txn);
        bit [XLEN-1:0] expected;
        bit [XLEN-1:0] result;

        expected = model_read(txn.addr);

        if (txn.rdata !== expected)
            `uvm_error("CACHE_SCB", $sformatf(
                "cache%0d atomic old-value mismatch addr=%h op=%s mem=%s size=%0d wstrb=%h expected=%h actual=%h",
                txn.cache_id, txn.addr, txn.op.name(), txn.mem_type.name(),
                txn.size, txn.wstrb, expected, txn.rdata))

        result = execute_atomic(txn.op, expected, txn.wdata, txn.compare_data);
        model_write(txn.addr, result, txn.wstrb);
    endfunction

    /*
     * Store response
     */
    function void check_write(cache_txn txn);
        model_write(txn.addr, txn.wdata, txn.wstrb);
    endfunction

    function void write(cache_txn txn);
        if (!txn.atomic_success) begin
            rejected_count++;
            return;
        end

        if (cpu_op_is_atomic(txn.op))
            check_atomic(txn);
        else if (cpu_op_is_write(txn.op))
            check_write(txn);
        else
            check_read(txn);
    endfunction

endclass : cache_scb
