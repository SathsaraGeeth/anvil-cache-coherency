/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module write_state_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _port_attempt_ack,
  input logic[0:0] _port_attempt_valid,
  input logic[65:0] _port_attempt_0,
  input logic[0:0] _port_commit_ack,
  output logic[0:0] _port_commit_valid,
  output logic[65:0] _port_commit_0
);
  logic[65:0] committed_q;
  logic[0:0] noop_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$11;
  logic[0:0] thread_0_wire$10;
  logic[65:0] thread_0_wire$9;
  logic[0:0] thread_0_wire$8;
  logic[0:0] thread_0_wire$7;
  logic[1:0] thread_0_wire$5;
  logic[0:0] thread_0_wire$4;
  logic[1:0] thread_0_wire$2;
  logic[65:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _port_attempt_valid;
  assign thread_0_wire$1 = _port_attempt_0;
  assign thread_0_wire$2 = thread_0_wire$1[64 +: 2];
  localparam logic[1:0] thread_0_wire$3 = 2'd3;
  assign thread_0_wire$4 = thread_0_wire$2 == thread_0_wire$3;
  assign thread_0_wire$5 = thread_0_wire$1[64 +: 2];
  localparam logic[1:0] thread_0_wire$6 = 2'd2;
  assign thread_0_wire$7 = thread_0_wire$5 == thread_0_wire$6;
  assign thread_0_wire$8 = thread_0_wire$4 || thread_0_wire$7;
  assign thread_0_wire$9 = committed_q;
  assign thread_0_wire$10 = noop_q;
  assign thread_0_wire$11 = noop_q;
  for (genvar i = 0; i < 12; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_11_1_q, _thread_0_event_counter_11_1_n;
  logic _thread_0_event_syncstate_9_q, _thread_0_event_syncstate_9_n;
  logic _thread_0_event_counter_8_1_q, _thread_0_event_counter_8_1_n;
  logic _thread_0_event_counter_6_1_q, _thread_0_event_counter_6_1_n;
  logic _thread_0_event_syncstate_4_q, _thread_0_event_syncstate_4_n;
  logic _thread_0_event_counter_2_1_q, _thread_0_event_counter_2_1_n;
  assign EVENTS0[11].event_current = _thread_0_event_counter_11_1_q;
  assign _thread_0_event_counter_11_1_n = EVENTS0[10].event_current;
  assign EVENTS0[10].event_current = EVENTS0[9].event_current || EVENTS0[6].event_current || EVENTS0[2].event_current;
  assign EVENTS0[9].event_current = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q) && _port_commit_ack;
    assign _thread_0_event_syncstate_9_n = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q) && !_port_commit_ack;
  assign EVENTS0[8].event_current = _thread_0_event_counter_8_1_q;
  assign _thread_0_event_counter_8_1_n = EVENTS0[7].event_current;
  assign EVENTS0[7].event_current = EVENTS0[4].event_current && thread_0_wire$8;
  assign EVENTS0[6].event_current = _thread_0_event_counter_6_1_q;
  assign _thread_0_event_counter_6_1_n = EVENTS0[5].event_current;
  assign EVENTS0[5].event_current = EVENTS0[4].event_current && !thread_0_wire$8;
  assign EVENTS0[4].event_current = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && _port_attempt_valid;
    assign _thread_0_event_syncstate_4_n = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q) && !_port_attempt_valid;
  assign EVENTS0[3].event_current = EVENTS0[0].event_current && thread_0_wire$0;
  assign EVENTS0[2].event_current = _thread_0_event_counter_2_1_q;
  assign _thread_0_event_counter_2_1_n = EVENTS0[1].event_current;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$0;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[11].event_current;
  assign _port_attempt_ack = (EVENTS0[3].event_current || _thread_0_event_syncstate_4_q);
  assign _port_commit_valid = (EVENTS0[8].event_current || _thread_0_event_syncstate_9_q);
  assign _port_commit_0 = thread_0_wire$9;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      committed_q <= '0;
      noop_q <= '0;
      _thread_0_event_counter_11_1_q <= '0;
      _thread_0_event_syncstate_9_q <= '0;
      _thread_0_event_counter_8_1_q <= '0;
      _thread_0_event_counter_6_1_q <= '0;
      _thread_0_event_syncstate_4_q <= '0;
      _thread_0_event_counter_2_1_q <= '0;
    end else begin
      if (EVENTS0[7].event_current) begin
        committed_q[0 +: 66] <= thread_0_wire$1;
      end
      if (EVENTS0[5].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$10;
      end
      if (EVENTS0[1].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$11;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_11_1_q <= _thread_0_event_counter_11_1_n;
      _thread_0_event_syncstate_9_q <= _thread_0_event_syncstate_9_n;
      _thread_0_event_counter_8_1_q <= _thread_0_event_counter_8_1_n;
      _thread_0_event_counter_6_1_q <= _thread_0_event_counter_6_1_n;
      _thread_0_event_syncstate_4_q <= _thread_0_event_syncstate_4_n;
      _thread_0_event_counter_2_1_q <= _thread_0_event_counter_2_1_n;
    end
  end
endmodule
