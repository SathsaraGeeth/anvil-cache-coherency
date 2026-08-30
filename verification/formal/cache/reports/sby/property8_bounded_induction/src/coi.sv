`default_nettype none
/* Formal harness: constrains the DUT interface and includes property.sv. */


module directory_fair_coi (
    input  logic i_clk,
    input logic i_rst_n,
    output logic f_req_valid_0,
    output logic f_req_valid_1,
    output logic f_req_ready_0,
    output logic f_req_ready_1
);
    logic r_previous_winner;

    assign f_req_valid_0 = 1'b1;
    assign f_req_valid_1 = 1'b1;

`ifdef SYMBIYOSYS_BOUNDED_FAIRNESS
    //  COI model
    // safety approximation of bounded service.
    localparam int FAIR_WAIT_BOUND = 8;
    localparam int FAIR_WAIT_W = $clog2(FAIR_WAIT_BOUND + 1);
    (* init = 4'b0000 *) logic [FAIR_WAIT_W-1:0] r_wait_0;
    (* init = 4'b0000 *) logic [FAIR_WAIT_W-1:0] r_wait_1;
    logic f_service_0, f_service_1;

    assign f_service_0 = f_req_valid_0 && f_req_ready_0;
    assign f_service_1 = f_req_valid_1 && f_req_ready_1;

    always_ff @(posedge i_clk) begin
        if (!i_rst_n) begin
            r_wait_0 <= '0;
            r_wait_1 <= '0;
        end else begin
            if (f_service_0 || !f_req_valid_0)
                r_wait_0 <= '0;
            else
                r_wait_0 <= r_wait_0 + 1'b1;

            if (f_service_1 || !f_req_valid_1)
                r_wait_1 <= '0;
            else
                r_wait_1 <= r_wait_1 + 1'b1;
        end
    end
`endif

    always_ff @(posedge i_clk) begin
        if (!i_rst_n)
            r_previous_winner <= 1'b1;
        else
            r_previous_winner <= ~r_previous_winner;
    end

    always_comb begin
`ifdef KILL_FAIRNESS
        // select client 1 every cycle.
        f_req_ready_0 = 1'b0;
        f_req_ready_1 = 1'b1;
`elsif KILL_JUSTICE
        // match the RTL KILL_JUSTICE winner override - client 1 is selected
        f_req_ready_0 = 1'b0;
        f_req_ready_1 = 1'b1;
`else
        f_req_ready_0 = r_previous_winner;
        f_req_ready_1 = !r_previous_winner;
`endif
    end

    `include "property.sv"
endmodule

`default_nettype wire
