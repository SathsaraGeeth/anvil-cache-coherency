module simulation_top (
    input  logic        i_clk,
    input  logic        i_rst_n,

    input  logic [63:0] i_cpu0_addr,
    input  logic [7:0]  i_cpu0_id,
    input  logic [3:0]  i_cpu0_op,
    input  logic        i_cpu0_mem_type,
    input  logic [2:0]  i_cpu0_size,
    input  logic [63:0] i_cpu0_wdata,
    input  logic [63:0] i_cpu0_compare_data,
    input  logic [7:0]  i_cpu0_wstrb,
    input  logic        i_cpu0_valid,
    output logic        o_cpu0_ready,
    output logic [7:0]  o_cpu0_rsp_id,
    output logic [63:0] o_cpu0_rdata,
    output logic        o_cpu0_atomic_success,
    output logic        o_cpu0_rsp_valid,
    input  logic        i_cpu0_rsp_ready,

    input  logic [63:0] i_cpu1_addr,
    input  logic [7:0]  i_cpu1_id,
    input  logic [3:0]  i_cpu1_op,
    input  logic        i_cpu1_mem_type,
    input  logic [2:0]  i_cpu1_size,
    input  logic [63:0] i_cpu1_wdata,
    input  logic [63:0] i_cpu1_compare_data,
    input  logic [7:0]  i_cpu1_wstrb,
    input  logic        i_cpu1_valid,
    output logic        o_cpu1_ready,
    output logic [7:0]  o_cpu1_rsp_id,
    output logic [63:0] o_cpu1_rdata,
    output logic        o_cpu1_atomic_success,
    output logic        o_cpu1_rsp_valid,
    input  logic        i_cpu1_rsp_ready
);
    logic [144:0] anvil_req       [1:0];
    logic         anvil_req_valid [1:0];
    logic         anvil_req_ready [1:0];
    logic [71:0]  anvil_rsp       [1:0];
    logic         anvil_rsp_valid [1:0];
    logic         anvil_rsp_ready [1:0];

    logic         outstanding_q   [1:0];
    logic         reject_valid_q  [1:0];
    logic [7:0]   reject_id_q     [1:0];
    logic         supported       [1:0];
    logic         request_fire    [1:0];

    always_comb begin
        supported[0] = !i_cpu0_mem_type &&
                       ((i_cpu0_op == 4'd0) || (i_cpu0_op == 4'd1));
        supported[1] = !i_cpu1_mem_type &&
                       ((i_cpu1_op == 4'd0) || (i_cpu1_op == 4'd1));

        anvil_req[0] = {i_cpu0_addr, i_cpu0_id, i_cpu0_op[0],
                        i_cpu0_wdata << (8 * i_cpu0_addr[2:0]),
                        i_cpu0_wstrb << i_cpu0_addr[2:0]};
        anvil_req[1] = {i_cpu1_addr, i_cpu1_id, i_cpu1_op[0],
                        i_cpu1_wdata << (8 * i_cpu1_addr[2:0]),
                        i_cpu1_wstrb << i_cpu1_addr[2:0]};

        anvil_req_valid[0] = i_cpu0_valid && supported[0] &&
                             !outstanding_q[0] && !reject_valid_q[0];
        anvil_req_valid[1] = i_cpu1_valid && supported[1] &&
                             !outstanding_q[1] && !reject_valid_q[1];

        o_cpu0_ready = !outstanding_q[0] && !reject_valid_q[0] &&
                       (!supported[0] || anvil_req_ready[0]);
        o_cpu1_ready = !outstanding_q[1] && !reject_valid_q[1] &&
                       (!supported[1] || anvil_req_ready[1]);
        request_fire[0] = i_cpu0_valid && o_cpu0_ready;
        request_fire[1] = i_cpu1_valid && o_cpu1_ready;

        o_cpu0_rsp_valid = reject_valid_q[0] || anvil_rsp_valid[0];
        o_cpu0_rsp_id = reject_valid_q[0] ? reject_id_q[0] : anvil_rsp[0][71:64];
        o_cpu0_rdata = reject_valid_q[0] ? 64'd0 : anvil_rsp[0][63:0];
        o_cpu0_atomic_success = !reject_valid_q[0];
        anvil_rsp_ready[0] = i_cpu0_rsp_ready && !reject_valid_q[0];

        o_cpu1_rsp_valid = reject_valid_q[1] || anvil_rsp_valid[1];
        o_cpu1_rsp_id = reject_valid_q[1] ? reject_id_q[1] : anvil_rsp[1][71:64];
        o_cpu1_rdata = reject_valid_q[1] ? 64'd0 : anvil_rsp[1][63:0];
        o_cpu1_atomic_success = !reject_valid_q[1];
        anvil_rsp_ready[1] = i_cpu1_rsp_ready && !reject_valid_q[1];
    end

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            outstanding_q[0]  <= 1'b0;
            outstanding_q[1]  <= 1'b0;
            reject_valid_q[0] <= 1'b0;
            reject_valid_q[1] <= 1'b0;
            reject_id_q[0]    <= '0;
            reject_id_q[1]    <= '0;
        end else begin
            if (anvil_rsp_valid[0] && anvil_rsp_ready[0])
                outstanding_q[0] <= 1'b0;
            if (anvil_rsp_valid[1] && anvil_rsp_ready[1])
                outstanding_q[1] <= 1'b0;
            if (reject_valid_q[0] && i_cpu0_rsp_ready)
                reject_valid_q[0] <= 1'b0;
            if (reject_valid_q[1] && i_cpu1_rsp_ready)
                reject_valid_q[1] <= 1'b0;

            if (request_fire[0]) begin
                outstanding_q[0]  <= supported[0];
                reject_valid_q[0] <= !supported[0];
                reject_id_q[0]    <= i_cpu0_id;
            end
            if (request_fire[1]) begin
                outstanding_q[1]  <= supported[1];
                reject_valid_q[1] <= !supported[1];
                reject_id_q[1]    <= i_cpu1_id;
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

    logic _unused;
    always_comb
        _unused = ^{i_cpu0_size, i_cpu0_compare_data,
                    i_cpu1_size, i_cpu1_compare_data};
endmodule
