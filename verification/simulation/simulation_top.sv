import core_pkg::*;
import cache_pkg::*;
import interface_pkg::*;

module simulation_top (
    input logic                     i_clk,
    input logic                     i_rst_n,

    input logic [PHY_ADDR_W-1:0]    i_cpu0_addr,
    input logic [CPU_REQ_ID_W-1:0]  i_cpu0_id,
    input cpu_mem_op_e              i_cpu0_op,
    input mem_type_e                i_cpu0_mem_type,
    input logic [2:0]               i_cpu0_size,
    input logic [XLEN-1:0]          i_cpu0_wdata,
    input logic [XLEN-1:0]          i_cpu0_compare_data,
    input logic [XLEN/8-1:0]        i_cpu0_wstrb,
    input logic                     i_cpu0_valid,
    output logic                    o_cpu0_ready,
    output logic [CPU_REQ_ID_W-1:0] o_cpu0_rsp_id,
    output logic [XLEN-1:0]         o_cpu0_rdata,
    output logic                    o_cpu0_atomic_success,
    output logic                    o_cpu0_rsp_valid,
    input logic                     i_cpu0_rsp_ready,

    input logic [PHY_ADDR_W-1:0]    i_cpu1_addr,
    input logic [CPU_REQ_ID_W-1:0]  i_cpu1_id,
    input cpu_mem_op_e              i_cpu1_op,
    input mem_type_e                i_cpu1_mem_type,
    input logic [2:0]               i_cpu1_size,
    input logic [XLEN-1:0]          i_cpu1_wdata,
    input logic [XLEN-1:0]          i_cpu1_compare_data,
    input logic [XLEN/8-1:0]        i_cpu1_wstrb,
    input logic                     i_cpu1_valid,
    output logic                    o_cpu1_ready,
    output logic [CPU_REQ_ID_W-1:0] o_cpu1_rsp_id,
    output logic [XLEN-1:0]         o_cpu1_rdata,
    output logic                    o_cpu1_atomic_success,
    output logic                    o_cpu1_rsp_valid,
    input logic                     i_cpu1_rsp_ready,
    output logic                    o_scoreboard_duplicate,
    output logic                    o_directory_exclusive_violation,
    output logic                    o_bad_snoop_ack_completed,
    output logic                    o_stalled_output_changed
);
    cpu_req_t cpu_req       [NUM_CACHES-1:0];
    logic     cpu_req_valid [NUM_CACHES-1:0];
    logic     cpu_req_ready [NUM_CACHES-1:0];
    cpu_rsp_t cpu_rsp       [NUM_CACHES-1:0];
    logic     cpu_rsp_valid [NUM_CACHES-1:0];
    logic     cpu_rsp_ready [NUM_CACHES-1:0];

    assign o_scoreboard_duplicate =
        dut.u_directory.r_scoreboard[0].valid &&
        dut.u_directory.r_scoreboard[1].valid &&
        (dut.u_directory.r_scoreboard[0].addr ==
         dut.u_directory.r_scoreboard[1].addr);

    assign o_directory_exclusive_violation =
        dut.u_directory.r_dir[0].valid &&
        dut.u_directory.r_dir[0].owner_valid &&
        (dut.u_directory.r_dir[0].sharers != '0);

    assign o_bad_snoop_ack_completed = dut.u_directory.p0_s4_complete &&
                                       !dut.u_directory.p0_s4_ack_match;

    coh_rsp_t saved_rsp [NUM_CACHES-1:0];
    coh_snp_t saved_snp [NUM_CACHES-1:0];
    logic     rsp_stalled [NUM_CACHES-1:0];
    logic     snp_stalled [NUM_CACHES-1:0];

    always_ff @(posedge i_clk) begin
        if (!i_rst_n) begin
            saved_rsp                <= '{default: '0};
            saved_snp                <= '{default: '0};
            rsp_stalled              <= '{default: 1'b0};
            snp_stalled              <= '{default: 1'b0};
            o_stalled_output_changed <= 1'b0;
        end else begin
            for (int client = 0; client < NUM_CACHES; client++) begin
                if (dut.w_coh_rsp_valid[client] && !dut.w_coh_rsp_ready[client]) begin
                    if (rsp_stalled[client] && (dut.w_coh_rsp[client] != saved_rsp[client]))
                        o_stalled_output_changed <= 1'b1;
                    saved_rsp[client]   <= dut.w_coh_rsp[client];
                    rsp_stalled[client] <= 1'b1;
                end else begin
                    rsp_stalled[client] <= 1'b0;
                end
                if (dut.w_coh_snp_valid[client] && !dut.w_coh_snp_ready[client]) begin
                    if (snp_stalled[client] && (dut.w_coh_snp[client] != saved_snp[client]))
                        o_stalled_output_changed <= 1'b1;
                    saved_snp[client]   <= dut.w_coh_snp[client];
                    snp_stalled[client] <= 1'b1;
                end else begin
                    snp_stalled[client] <= 1'b0;
                end
            end
        end
    end

    always_comb begin
        cpu_req[0]            = '{addr: i_cpu0_addr, id: i_cpu0_id, op: i_cpu0_op,
                                  mem_type: i_cpu0_mem_type, size: i_cpu0_size,
                                  wdata: i_cpu0_wdata, compare_data: i_cpu0_compare_data,
                                  wstrb: i_cpu0_wstrb};
        cpu_req[1]            = '{addr: i_cpu1_addr, id: i_cpu1_id, op: i_cpu1_op,
                                  mem_type: i_cpu1_mem_type, size: i_cpu1_size,
                                  wdata: i_cpu1_wdata, compare_data: i_cpu1_compare_data,
                                  wstrb: i_cpu1_wstrb};

        cpu_req_valid[0]      = i_cpu0_valid;
        cpu_req_valid[1]      = i_cpu1_valid;
        cpu_rsp_ready[0]      = i_cpu0_rsp_ready;
        cpu_rsp_ready[1]      = i_cpu1_rsp_ready;

        o_cpu0_ready          = cpu_req_ready[0];
        o_cpu0_rsp_id         = cpu_rsp[0].id;
        o_cpu0_rdata          = cpu_rsp[0].rdata;
        o_cpu0_atomic_success = cpu_rsp[0].atomic_success;
        o_cpu0_rsp_valid      = cpu_rsp_valid[0];

        o_cpu1_ready          = cpu_req_ready[1];
        o_cpu1_rsp_id         = cpu_rsp[1].id;
        o_cpu1_rdata          = cpu_rsp[1].rdata;
        o_cpu1_atomic_success = cpu_rsp[1].atomic_success;
        o_cpu1_rsp_valid      = cpu_rsp_valid[1];
    end

    mem_subsystem_top dut (
        .i_clk           (i_clk),
        .i_rst_n         (i_rst_n),
        .i_cpu_req       (cpu_req),
        .i_cpu_req_valid (cpu_req_valid),
        .o_cpu_req_ready (cpu_req_ready),
        .o_cpu_rsp       (cpu_rsp),
        .o_cpu_rsp_valid (cpu_rsp_valid),
        .i_cpu_rsp_ready (cpu_rsp_ready)
    );
endmodule
