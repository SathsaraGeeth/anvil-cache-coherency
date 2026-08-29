/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module directory_ack_order_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _requester_req_ack,
  input logic[0:0] _requester_req_valid,
  input logic[586:0] _requester_req_0,
  input logic[0:0] _requester_rsp_ack,
  output logic[0:0] _requester_rsp_valid,
  output logic[521:0] _requester_rsp_0,
  input logic[0:0] _owner_snoop_ack,
  output logic[0:0] _owner_snoop_valid,
  output logic[72:0] _owner_snoop_0,
  output logic[0:0] _owner_snoop_rsp_ack,
  input logic[0:0] _owner_snoop_rsp_valid,
  input logic[521:0] _owner_snoop_rsp_0
);
  logic[0:0] noop_q;
  logic[521:0] response_q;
  logic[72:0] snoop_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$9;
  logic[521:0] thread_0_wire$8;
  logic[511:0] thread_0_wire$7;
  logic[521:0] thread_0_wire$5;
  logic[72:0] thread_0_wire$4;
  logic[63:0] thread_0_wire$3;
  logic[586:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _requester_req_valid;
  assign thread_0_wire$1 = _requester_req_0;
  localparam logic[0:0] thread_0_wire$2 = 1'd1;
  assign thread_0_wire$3 = thread_0_wire$1[512 +: 64];
  assign thread_0_wire$4 = snoop_q;
  assign thread_0_wire$5 = _owner_snoop_rsp_0;
  localparam logic[1:0] thread_0_wire$6 = 2'd3;
  assign thread_0_wire$7 = thread_0_wire$5[0 +: 512];
  assign thread_0_wire$8 = response_q;
  assign thread_0_wire$9 = noop_q;
  for (genvar i = 0; i < 12; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_11_1_q, _thread_0_event_counter_11_1_n;
  logic _thread_0_event_syncstate_9_q, _thread_0_event_syncstate_9_n;
  logic _thread_0_event_counter_8_1_q, _thread_0_event_counter_8_1_n;
  logic _thread_0_event_syncstate_7_q, _thread_0_event_syncstate_7_n;
  logic _thread_0_event_syncstate_6_q, _thread_0_event_syncstate_6_n;
  logic _thread_0_event_counter_5_1_q, _thread_0_event_counter_5_1_n;
  logic _thread_0_event_syncstate_4_q, _thread_0_event_syncstate_4_n;
  logic _thread_0_event_counter_2_1_q, _thread_0_event_counter_2_1_n;
  assign EVENTS0[11].event_current = _thread_0_event_counter_11_1_q;
  assign _thread_0_event_counter_11_1_n = EVENTS0[10].event_current;
  assign EVENTS0[10].event_current = EVENTS0[9].event_current || EVENTS0[2].event_current;
  assign EVENTS0[9].event_current = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q) && _requester_rsp_ack;
    assign _thread_0_event_syncstate_9_n = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q) && !_requester_rsp_ack;
  assign EVENTS0[8].event_current = _thread_0_event_counter_8_1_q;
  assign _thread_0_event_counter_8_1_n = EVENTS0[7].event_current;
  assign EVENTS0[7].event_current = (EVENTS0[6].event_current || _thread_0_event_syncstate_7_q) && _owner_snoop_rsp_valid;
    assign _thread_0_event_syncstate_7_n = (EVENTS0[6].event_current || _thread_0_event_syncstate_7_q) && !_owner_snoop_rsp_valid;
  assign EVENTS0[6].event_current = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && _owner_snoop_ack;
    assign _thread_0_event_syncstate_6_n = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && !_owner_snoop_ack;
  assign EVENTS0[5].event_current = _thread_0_event_counter_5_1_q;
  assign _thread_0_event_counter_5_1_n = EVENTS0[4].event_current;
  assign EVENTS0[4].event_current = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && _requester_req_valid;
    assign _thread_0_event_syncstate_4_n = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && !_requester_req_valid;
  assign EVENTS0[3].event_current = EVENTS0[0].event_current && thread_0_wire$0;
  assign EVENTS0[2].event_current = _thread_0_event_counter_2_1_q;
  assign _thread_0_event_counter_2_1_n = EVENTS0[1].event_current;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$0;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[11].event_current;
  assign _requester_req_ack = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q);
  assign _owner_snoop_rsp_ack = (EVENTS0[6].event_current || _thread_0_event_syncstate_7_q);
  assign _requester_rsp_valid = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q);
  assign _requester_rsp_0 = thread_0_wire$8;
  assign _owner_snoop_valid = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q);
  assign _owner_snoop_0 = thread_0_wire$4;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      noop_q <= '0;
      response_q <= '0;
      snoop_q <= '0;
      _thread_0_event_counter_11_1_q <= '0;
      _thread_0_event_syncstate_9_q <= '0;
      _thread_0_event_counter_8_1_q <= '0;
      _thread_0_event_syncstate_7_q <= '0;
      _thread_0_event_syncstate_6_q <= '0;
      _thread_0_event_counter_5_1_q <= '0;
      _thread_0_event_syncstate_4_q <= '0;
      _thread_0_event_counter_2_1_q <= '0;
    end else begin
      if (EVENTS0[7].event_current) begin
        response_q[0 +: 512] <= thread_0_wire$7;
        response_q[512 +: 2] <= thread_0_wire$6;
      end
      if (EVENTS0[4].event_current) begin
        snoop_q[0 +: 64] <= thread_0_wire$3;
        snoop_q[64 +: 1] <= thread_0_wire$2;
      end
      if (EVENTS0[1].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$9;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_11_1_q <= _thread_0_event_counter_11_1_n;
      _thread_0_event_syncstate_9_q <= _thread_0_event_syncstate_9_n;
      _thread_0_event_counter_8_1_q <= _thread_0_event_counter_8_1_n;
      _thread_0_event_syncstate_7_q <= _thread_0_event_syncstate_7_n;
      _thread_0_event_syncstate_6_q <= _thread_0_event_syncstate_6_n;
      _thread_0_event_counter_5_1_q <= _thread_0_event_counter_5_1_n;
      _thread_0_event_syncstate_4_q <= _thread_0_event_syncstate_4_n;
      _thread_0_event_counter_2_1_q <= _thread_0_event_counter_2_1_n;
    end
  end
endmodule
