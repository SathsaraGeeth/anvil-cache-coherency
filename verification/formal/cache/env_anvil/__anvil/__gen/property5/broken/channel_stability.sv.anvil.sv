/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module channel_stability_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _port_req_ack,
  input logic[0:0] _port_req_valid,
  input logic[144:0] _port_req_0,
  input logic[0:0] _port_rsp_ack,
  output logic[0:0] _port_rsp_valid,
  output logic[71:0] _port_rsp_0
);
  logic formal_fault_toggle;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (~rst_ni) formal_fault_toggle <= 1'b0;
    else formal_fault_toggle <= ~formal_fault_toggle;
  end
  logic[0:0] noop_q;
  logic[71:0] response_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$5;
  logic[71:0] thread_0_wire$4;
  logic[63:0] thread_0_wire$3;
  logic[7:0] thread_0_wire$2;
  logic[144:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _port_req_valid;
  assign thread_0_wire$1 = _port_req_0;
  assign thread_0_wire$2 = thread_0_wire$1[73 +: 8];
  assign thread_0_wire$3 = thread_0_wire$1[8 +: 64];
  assign thread_0_wire$4 = response_q;
  assign thread_0_wire$5 = noop_q;
  for (genvar i = 0; i < 9; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_8_1_q, _thread_0_event_counter_8_1_n;
  logic _thread_0_event_syncstate_6_q, _thread_0_event_syncstate_6_n;
  logic _thread_0_event_counter_5_1_q, _thread_0_event_counter_5_1_n;
  logic _thread_0_event_syncstate_4_q, _thread_0_event_syncstate_4_n;
  logic _thread_0_event_counter_2_1_q, _thread_0_event_counter_2_1_n;
  assign EVENTS0[8].event_current = _thread_0_event_counter_8_1_q;
  assign _thread_0_event_counter_8_1_n = EVENTS0[7].event_current;
  assign EVENTS0[7].event_current = EVENTS0[6].event_current || EVENTS0[2].event_current;
  assign EVENTS0[6].event_current = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && _port_rsp_ack;
    assign _thread_0_event_syncstate_6_n = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && !_port_rsp_ack;
  assign EVENTS0[5].event_current = _thread_0_event_counter_5_1_q;
  assign _thread_0_event_counter_5_1_n = EVENTS0[4].event_current;
  assign EVENTS0[4].event_current = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && _port_req_valid;
    assign _thread_0_event_syncstate_4_n = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && !_port_req_valid;
  assign EVENTS0[3].event_current = EVENTS0[0].event_current && thread_0_wire$0;
  assign EVENTS0[2].event_current = _thread_0_event_counter_2_1_q;
  assign _thread_0_event_counter_2_1_n = EVENTS0[1].event_current;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$0;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[8].event_current;
  assign _port_req_ack = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q);
  assign _port_rsp_valid = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q);
  assign _port_rsp_0 = formal_fault_toggle ? ~thread_0_wire$4 : thread_0_wire$4;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      noop_q <= '0;
      response_q <= '0;
      _thread_0_event_counter_8_1_q <= '0;
      _thread_0_event_syncstate_6_q <= '0;
      _thread_0_event_counter_5_1_q <= '0;
      _thread_0_event_syncstate_4_q <= '0;
      _thread_0_event_counter_2_1_q <= '0;
    end else begin
      if (EVENTS0[4].event_current) begin
        response_q[0 +: 64] <= thread_0_wire$3;
        response_q[64 +: 8] <= thread_0_wire$2;
      end
      if (EVENTS0[1].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$5;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_8_1_q <= _thread_0_event_counter_8_1_n;
      _thread_0_event_syncstate_6_q <= _thread_0_event_syncstate_6_n;
      _thread_0_event_counter_5_1_q <= _thread_0_event_counter_5_1_n;
      _thread_0_event_syncstate_4_q <= _thread_0_event_syncstate_4_n;
      _thread_0_event_counter_2_1_q <= _thread_0_event_counter_2_1_n;
    end
  end
endmodule
