/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module fairness_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _cpu0_req_ack,
  input logic[0:0] _cpu0_req_valid,
  input logic[0:0] _cpu0_req_0,
  input logic[0:0] _cpu0_rsp_ack,
  output logic[0:0] _cpu0_rsp_valid,
  output logic[0:0] _cpu0_rsp_0,
  output logic[0:0] _cpu1_req_ack,
  input logic[0:0] _cpu1_req_valid,
  input logic[0:0] _cpu1_req_0,
  input logic[0:0] _cpu1_rsp_ack,
  output logic[0:0] _cpu1_rsp_valid,
  output logic[0:0] _cpu1_rsp_0
);
  logic[0:0] last_client_q;
  logic[0:0] response_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$18;
  logic[0:0] thread_0_wire$17;
  logic[0:0] thread_0_wire$16;
  logic[0:0] thread_0_wire$14;
  logic[0:0] thread_0_wire$13;
  logic[0:0] thread_0_wire$12;
  logic[0:0] thread_0_wire$11;
  logic[0:0] thread_0_wire$9;
  logic[0:0] thread_0_wire$8;
  logic[0:0] thread_0_wire$7;
  logic[0:0] thread_0_wire$6;
  logic[0:0] thread_0_wire$4;
  logic[0:0] thread_0_wire$3;
  logic[0:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _cpu0_req_valid;
  assign thread_0_wire$1 = last_client_q;
  localparam logic[0:0] thread_0_wire$2 = 1'b1;
  assign thread_0_wire$3 = thread_0_wire$1 == thread_0_wire$2;
  assign thread_0_wire$4 = _cpu1_req_valid;
  localparam logic[0:0] thread_0_wire$5 = 1'b0;
  assign thread_0_wire$6 = thread_0_wire$4 == thread_0_wire$5;
  assign thread_0_wire$7 = thread_0_wire$3 || thread_0_wire$6;
  assign thread_0_wire$8 = thread_0_wire$0 && thread_0_wire$7;
  assign thread_0_wire$9 = _cpu0_req_0;
  localparam logic[0:0] thread_0_wire$10 = 1'b0;
  assign thread_0_wire$11 = thread_0_wire$9[0 +: 1];
  assign thread_0_wire$12 = response_q;
  assign thread_0_wire$13 = _cpu1_req_valid;
  assign thread_0_wire$14 = _cpu1_req_0;
  localparam logic[0:0] thread_0_wire$15 = 1'b1;
  assign thread_0_wire$16 = thread_0_wire$14[0 +: 1];
  assign thread_0_wire$17 = response_q;
  assign thread_0_wire$18 = last_client_q;
  for (genvar i = 0; i < 14; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_13_1_q, _thread_0_event_counter_13_1_n;
  logic _thread_0_event_syncstate_11_q, _thread_0_event_syncstate_11_n;
  logic _thread_0_event_counter_10_1_q, _thread_0_event_counter_10_1_n;
  logic _thread_0_event_syncstate_9_q, _thread_0_event_syncstate_9_n;
  logic _thread_0_event_counter_7_1_q, _thread_0_event_counter_7_1_n;
  logic _thread_0_event_syncstate_4_q, _thread_0_event_syncstate_4_n;
  logic _thread_0_event_counter_3_1_q, _thread_0_event_counter_3_1_n;
  logic _thread_0_event_syncstate_2_q, _thread_0_event_syncstate_2_n;
  assign EVENTS0[13].event_current = _thread_0_event_counter_13_1_q;
  assign _thread_0_event_counter_13_1_n = EVENTS0[12].event_current;
  assign EVENTS0[12].event_current = EVENTS0[11].event_current || EVENTS0[7].event_current || EVENTS0[4].event_current;
  assign EVENTS0[11].event_current = (EVENTS0[10].event_current || _thread_0_event_syncstate_11_q) && _cpu1_rsp_ack;
    assign _thread_0_event_syncstate_11_n = (EVENTS0[10].event_current || _thread_0_event_syncstate_11_q) && !_cpu1_rsp_ack;
  assign EVENTS0[10].event_current = _thread_0_event_counter_10_1_q;
  assign _thread_0_event_counter_10_1_n = EVENTS0[9].event_current;
  assign EVENTS0[9].event_current = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q) && _cpu1_req_valid;
    assign _thread_0_event_syncstate_9_n = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q) && !_cpu1_req_valid;
  assign EVENTS0[8].event_current = EVENTS0[5].event_current && thread_0_wire$13;
  assign EVENTS0[7].event_current = _thread_0_event_counter_7_1_q;
  assign _thread_0_event_counter_7_1_n = EVENTS0[6].event_current;
  assign EVENTS0[6].event_current = EVENTS0[5].event_current && !thread_0_wire$13;
  assign EVENTS0[5].event_current = EVENTS0[0].event_current && !thread_0_wire$8;
  assign EVENTS0[4].event_current = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && _cpu0_rsp_ack;
    assign _thread_0_event_syncstate_4_n = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && !_cpu0_rsp_ack;
  assign EVENTS0[3].event_current = _thread_0_event_counter_3_1_q;
  assign _thread_0_event_counter_3_1_n = EVENTS0[2].event_current;
  assign EVENTS0[2].event_current = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && _cpu0_req_valid;
    assign _thread_0_event_syncstate_2_n = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && !_cpu0_req_valid;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && thread_0_wire$8;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[13].event_current;
  assign _cpu0_req_ack = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q);
  assign _cpu1_req_ack = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q);
  assign _cpu1_rsp_valid = (EVENTS0[10].event_current || _thread_0_event_syncstate_11_q);
  assign _cpu1_rsp_0 = thread_0_wire$17;
  assign _cpu0_rsp_valid = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q);
  assign _cpu0_rsp_0 = thread_0_wire$12;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      last_client_q <= '0;
      response_q <= '0;
      _thread_0_event_counter_13_1_q <= '0;
      _thread_0_event_syncstate_11_q <= '0;
      _thread_0_event_counter_10_1_q <= '0;
      _thread_0_event_syncstate_9_q <= '0;
      _thread_0_event_counter_7_1_q <= '0;
      _thread_0_event_syncstate_4_q <= '0;
      _thread_0_event_counter_3_1_q <= '0;
      _thread_0_event_syncstate_2_q <= '0;
    end else begin
      if (EVENTS0[9].event_current) begin
        response_q[0 +: 1] <= thread_0_wire$16;
        last_client_q[0 +: 1] <= thread_0_wire$15;
      end
      if (EVENTS0[6].event_current) begin
        last_client_q[0 +: 1] <= thread_0_wire$18;
      end
      if (EVENTS0[2].event_current) begin
        response_q[0 +: 1] <= thread_0_wire$11;
        last_client_q[0 +: 1] <= thread_0_wire$10;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_13_1_q <= _thread_0_event_counter_13_1_n;
      _thread_0_event_syncstate_11_q <= _thread_0_event_syncstate_11_n;
      _thread_0_event_counter_10_1_q <= _thread_0_event_counter_10_1_n;
      _thread_0_event_syncstate_9_q <= _thread_0_event_syncstate_9_n;
      _thread_0_event_counter_7_1_q <= _thread_0_event_counter_7_1_n;
      _thread_0_event_syncstate_4_q <= _thread_0_event_syncstate_4_n;
      _thread_0_event_counter_3_1_q <= _thread_0_event_counter_3_1_n;
      _thread_0_event_syncstate_2_q <= _thread_0_event_syncstate_2_n;
    end
  end
endmodule
