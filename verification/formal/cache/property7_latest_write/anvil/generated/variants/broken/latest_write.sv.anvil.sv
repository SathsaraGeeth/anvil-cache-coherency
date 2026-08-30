/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module latest_write_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _cpu0_req_ack,
  input logic[0:0] _cpu0_req_valid,
  input logic[64:0] _cpu0_req_0,
  input logic[0:0] _cpu0_rsp_ack,
  output logic[0:0] _cpu0_rsp_valid,
  output logic[128:0] _cpu0_rsp_0,
  output logic[0:0] _cpu1_req_ack,
  input logic[0:0] _cpu1_req_valid,
  input logic[64:0] _cpu1_req_0,
  input logic[0:0] _cpu1_rsp_ack,
  output logic[0:0] _cpu1_rsp_valid,
  output logic[128:0] _cpu1_rsp_0
);
  logic[63:0] line_q;
  logic[0:0] noop_q;
  logic[128:0] response_q;
`ifndef SYMBIYOSYS_COMPATIBLE
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
`endif
  logic[0:0] thread_0_wire$26;
  logic[128:0] thread_0_wire$25;
  logic[63:0] thread_0_wire$24;
  logic[63:0] thread_0_wire$23;
  logic[63:0] thread_0_wire$21;
  logic[63:0] thread_0_wire$19;
  logic[63:0] thread_0_wire$18;
  logic[63:0] thread_0_wire$16;
  logic[0:0] thread_0_wire$15;
  logic[64:0] thread_0_wire$14;
  logic[0:0] thread_0_wire$13;
  logic[128:0] thread_0_wire$12;
  logic[63:0] thread_0_wire$11;
  logic[63:0] thread_0_wire$10;
  logic[63:0] thread_0_wire$8;
  logic[63:0] thread_0_wire$6;
  logic[63:0] thread_0_wire$5;
  logic[63:0] thread_0_wire$3;
  logic[0:0] thread_0_wire$2;
  logic[64:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _cpu0_req_valid;
  assign thread_0_wire$1 = _cpu0_req_0;
  assign thread_0_wire$2 = thread_0_wire$1[64 +: 1];
  assign thread_0_wire$3 = thread_0_wire$1[0 +: 64];
  localparam logic[0:0] thread_0_wire$4 = 1'b0;
  assign thread_0_wire$5 = thread_0_wire$1[0 +: 64];
  assign thread_0_wire$6 = thread_0_wire$1[0 +: 64];
  localparam logic[0:0] thread_0_wire$7 = 1'b1;
  assign thread_0_wire$8 = line_q;
  localparam logic[63:0] thread_0_wire$9 = 64'b1;
  assign thread_0_wire$10 = thread_0_wire$8 ^ thread_0_wire$9;
  assign thread_0_wire$11 = line_q;
  assign thread_0_wire$12 = response_q;
  assign thread_0_wire$13 = _cpu1_req_valid;
  assign thread_0_wire$14 = _cpu1_req_0;
  assign thread_0_wire$15 = thread_0_wire$14[64 +: 1];
  assign thread_0_wire$16 = thread_0_wire$14[0 +: 64];
  localparam logic[0:0] thread_0_wire$17 = 1'b0;
  assign thread_0_wire$18 = thread_0_wire$14[0 +: 64];
  assign thread_0_wire$19 = thread_0_wire$14[0 +: 64];
  localparam logic[0:0] thread_0_wire$20 = 1'b1;
  assign thread_0_wire$21 = line_q;
  localparam logic[63:0] thread_0_wire$22 = 64'b1;
  assign thread_0_wire$23 = thread_0_wire$21 ^ thread_0_wire$22;
  assign thread_0_wire$24 = line_q;
  assign thread_0_wire$25 = response_q;
  assign thread_0_wire$26 = noop_q;
  for (genvar i = 0; i < 18; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_17_1_q, _thread_0_event_counter_17_1_n;
  logic _thread_0_event_syncstate_15_q, _thread_0_event_syncstate_15_n;
  logic _thread_0_event_counter_14_1_q, _thread_0_event_counter_14_1_n;
  logic _thread_0_event_counter_13_1_q, _thread_0_event_counter_13_1_n;
  logic _thread_0_event_syncstate_11_q, _thread_0_event_syncstate_11_n;
  logic _thread_0_event_counter_10_1_q, _thread_0_event_counter_10_1_n;
  logic _thread_0_event_syncstate_7_q, _thread_0_event_syncstate_7_n;
  logic _thread_0_event_syncstate_3_q, _thread_0_event_syncstate_3_n;
  assign EVENTS0[17].event_current = _thread_0_event_counter_17_1_q;
  assign _thread_0_event_counter_17_1_n = EVENTS0[16].event_current;
  assign EVENTS0[16].event_current = EVENTS0[15].event_current || EVENTS0[13].event_current || EVENTS0[11].event_current;
  assign EVENTS0[15].event_current = (EVENTS0[14].event_current || _thread_0_event_syncstate_15_q) && _cpu1_rsp_ack;
    assign _thread_0_event_syncstate_15_n = (EVENTS0[14].event_current || _thread_0_event_syncstate_15_q) && !_cpu1_rsp_ack;
  assign EVENTS0[14].event_current = _thread_0_event_counter_14_1_q;
  assign _thread_0_event_counter_14_1_n = EVENTS0[3].event_current;
  assign EVENTS0[13].event_current = _thread_0_event_counter_13_1_q;
  assign _thread_0_event_counter_13_1_n = EVENTS0[12].event_current;
  assign EVENTS0[12].event_current = EVENTS0[1].event_current && !thread_0_wire$13;
  assign EVENTS0[11].event_current = (EVENTS0[10].event_current || _thread_0_event_syncstate_11_q) && _cpu0_rsp_ack;
    assign _thread_0_event_syncstate_11_n = (EVENTS0[10].event_current || _thread_0_event_syncstate_11_q) && !_cpu0_rsp_ack;
  assign EVENTS0[10].event_current = _thread_0_event_counter_10_1_q;
  assign _thread_0_event_counter_10_1_n = EVENTS0[7].event_current;
  assign EVENTS0[9].event_current = EVENTS0[7].event_current && thread_0_wire$2;
  assign EVENTS0[8].event_current = EVENTS0[7].event_current && !thread_0_wire$2;
  assign EVENTS0[7].event_current = (EVENTS0[6].event_current || _thread_0_event_syncstate_7_q) && _cpu0_req_valid;
    assign _thread_0_event_syncstate_7_n = (EVENTS0[6].event_current || _thread_0_event_syncstate_7_q) && !_cpu0_req_valid;
  assign EVENTS0[6].event_current = EVENTS0[0].event_current && thread_0_wire$0;
  assign EVENTS0[5].event_current = EVENTS0[3].event_current && thread_0_wire$15;
  assign EVENTS0[4].event_current = EVENTS0[3].event_current && !thread_0_wire$15;
  assign EVENTS0[3].event_current = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && _cpu1_req_valid;
    assign _thread_0_event_syncstate_3_n = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && !_cpu1_req_valid;
  assign EVENTS0[2].event_current = EVENTS0[1].event_current && thread_0_wire$13;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$0;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[17].event_current;
  assign _cpu0_req_ack = (EVENTS0[6].event_current || _thread_0_event_syncstate_7_q);
  assign _cpu1_req_ack = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q);
  assign _cpu1_rsp_valid = (EVENTS0[14].event_current || _thread_0_event_syncstate_15_q);
  assign _cpu1_rsp_0 = thread_0_wire$25;
  assign _cpu0_rsp_valid = (EVENTS0[10].event_current || _thread_0_event_syncstate_11_q);
  assign _cpu0_rsp_0 = thread_0_wire$12;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      line_q <= '0;
      noop_q <= '0;
      response_q <= '0;
      _thread_0_event_counter_17_1_q <= '0;
      _thread_0_event_syncstate_15_q <= '0;
      _thread_0_event_counter_14_1_q <= '0;
      _thread_0_event_counter_13_1_q <= '0;
      _thread_0_event_syncstate_11_q <= '0;
      _thread_0_event_counter_10_1_q <= '0;
      _thread_0_event_syncstate_7_q <= '0;
      _thread_0_event_syncstate_3_q <= '0;
    end else begin
      if (EVENTS0[12].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$26;
      end
      if (EVENTS0[9].event_current) begin
        response_q[0 +: 64] <= thread_0_wire$6;
        response_q[64 +: 64] <= thread_0_wire$5;
        response_q[128 +: 1] <= thread_0_wire$4;
        line_q[0 +: 64] <= thread_0_wire$3;
      end
      if (EVENTS0[8].event_current) begin
        response_q[0 +: 64] <= thread_0_wire$11;
        response_q[64 +: 64] <= thread_0_wire$10;
        response_q[128 +: 1] <= thread_0_wire$7;
      end
      if (EVENTS0[5].event_current) begin
        response_q[0 +: 64] <= thread_0_wire$19;
        response_q[64 +: 64] <= thread_0_wire$18;
        response_q[128 +: 1] <= thread_0_wire$17;
        line_q[0 +: 64] <= thread_0_wire$16;
      end
      if (EVENTS0[4].event_current) begin
        response_q[0 +: 64] <= thread_0_wire$24;
        response_q[64 +: 64] <= thread_0_wire$23;
        response_q[128 +: 1] <= thread_0_wire$20;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_17_1_q <= _thread_0_event_counter_17_1_n;
      _thread_0_event_syncstate_15_q <= _thread_0_event_syncstate_15_n;
      _thread_0_event_counter_14_1_q <= _thread_0_event_counter_14_1_n;
      _thread_0_event_counter_13_1_q <= _thread_0_event_counter_13_1_n;
      _thread_0_event_syncstate_11_q <= _thread_0_event_syncstate_11_n;
      _thread_0_event_counter_10_1_q <= _thread_0_event_counter_10_1_n;
      _thread_0_event_syncstate_7_q <= _thread_0_event_syncstate_7_n;
      _thread_0_event_syncstate_3_q <= _thread_0_event_syncstate_3_n;
    end
  end
endmodule
