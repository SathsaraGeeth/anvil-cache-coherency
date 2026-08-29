`include "uvm_macros.svh"
import uvm_pkg::*;
import core_pkg::*;
import cache_pkg::*;
import interface_pkg::*;
import coherency_pkg::*;

module cache_tb_top;
    cache_subsystem_if vif();

    mem_subsystem_top dut (
        .i_clk             (vif.clk),
        .i_rst_n           (vif.rst_n),
        .i_cpu_req         (vif.cpu_req),
        .i_cpu_req_valid   (vif.cpu_req_valid),
        .o_cpu_req_ready   (vif.cpu_req_ready),
        .o_cpu_rsp         (vif.cpu_rsp),
        .o_cpu_rsp_valid   (vif.cpu_rsp_valid),
        .i_cpu_rsp_ready   (vif.cpu_rsp_ready)
    );

    initial begin
        vif.clk = 1'b0;
        forever #5 
        vif.clk = ~vif.clk;
    end

    initial begin
        vif.rst_n = 1'b0;
        for (int i = 0; i < NUM_CACHES; i++) begin
            vif.cpu_req[i]       = '0;
            vif.cpu_req_valid[i] = 1'b0;
            vif.cpu_rsp_ready[i] = 1'b1;
        end
        repeat (5) @(posedge vif.clk);
        vif.rst_n = 1'b1;
    end

    initial begin
        uvm_config_db#(virtual cache_subsystem_if)::set(null, "*", "vif", vif);
        run_test("cache_test");
    end

    initial begin
        $dumpfile("cache_subsystem_tb.vcd");
        $dumpvars(0, cache_tb_top);
    end

    initial begin
        #101000000;
        `uvm_fatal("CACHE_TIMEOUT", "test exceeded 10.1M cycles... Timing out");
    end

endmodule: cache_tb_top
