/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module transient_state_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _port_req_ack,
  input logic[0:0] _port_req_valid,
  input logic[72:0] _port_req_0,
  output logic[0:0] _port_done_ack,
  input logic[0:0] _port_done_valid,
  input logic[0:0] _port_done_0,
  output logic f_waiting, output logic[72:0] f_current_request
);
  logic[72:0] current_request_q;
  logic[0:0] noop_q;
  logic[0:0] waiting_q;
  assign f_waiting = waiting_q;
  assign f_current_request = current_request_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$21;
  logic[7:0] thread_0_wire$20;
  logic[7:0] thread_0_wire$18;
  logic[72:0] thread_0_wire$17;
  logic[0:0] thread_0_wire$16;
  logic[0:0] thread_0_wire$14;
  logic[0:0] thread_0_wire$12;
  logic[0:0] thread_0_wire$11;
  logic[0:0] thread_0_wire$10;
  logic[0:0] thread_0_wire$9;
  logic[0:0] thread_0_wire$7;
  logic[72:0] thread_0_wire$5;
  logic[0:0] thread_0_wire$4;
  logic[0:0] thread_0_wire$3;
  logic[0:0] thread_0_wire$2;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = waiting_q;
  localparam logic[0:0] thread_0_wire$1 = 1'b0;
  assign thread_0_wire$2 = thread_0_wire$0 == thread_0_wire$1;
  assign thread_0_wire$3 = _port_req_valid;
  assign thread_0_wire$4 = thread_0_wire$2 && thread_0_wire$3;
  assign thread_0_wire$5 = _port_req_0;
  localparam logic[0:0] thread_0_wire$6 = 1'b1;
  assign thread_0_wire$7 = waiting_q;
  localparam logic[0:0] thread_0_wire$8 = 1'b1;
  assign thread_0_wire$9 = thread_0_wire$7 == thread_0_wire$8;
  assign thread_0_wire$10 = _port_done_valid;
  assign thread_0_wire$11 = thread_0_wire$9 && thread_0_wire$10;
  assign thread_0_wire$12 = _port_done_0;
  localparam logic[0:0] thread_0_wire$13 = 1'b0;
  assign thread_0_wire$14 = waiting_q;
  localparam logic[0:0] thread_0_wire$15 = 1'b1;
  assign thread_0_wire$16 = thread_0_wire$14 == thread_0_wire$15;
  assign thread_0_wire$17 = current_request_q;
  assign thread_0_wire$18 = thread_0_wire$17[0 +: 8];
  localparam logic[7:0] thread_0_wire$19 = 8'b1;
  assign thread_0_wire$20 = thread_0_wire$18 + thread_0_wire$19;
  assign thread_0_wire$21 = noop_q;
  for (genvar i = 0; i < 12; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_11_1_q, _thread_0_event_counter_11_1_n;
  logic _thread_0_event_counter_10_1_q, _thread_0_event_counter_10_1_n;
  logic _thread_0_event_syncstate_8_q, _thread_0_event_syncstate_8_n;
  logic _thread_0_event_syncstate_6_q, _thread_0_event_syncstate_6_n;
  assign EVENTS0[11].event_current = _thread_0_event_counter_11_1_q;
  assign _thread_0_event_counter_11_1_n = EVENTS0[10].event_current;
  assign EVENTS0[10].event_current = _thread_0_event_counter_10_1_q;
  assign _thread_0_event_counter_10_1_n = EVENTS0[9].event_current;
  assign EVENTS0[9].event_current = EVENTS0[8].event_current || EVENTS0[2].event_current || EVENTS0[6].event_current;
  assign EVENTS0[8].event_current = (EVENTS0[7].event_current || _thread_0_event_syncstate_8_q) && _port_done_valid;
    assign _thread_0_event_syncstate_8_n = (EVENTS0[7].event_current || _thread_0_event_syncstate_8_q) && !_port_done_valid;
  assign EVENTS0[7].event_current = EVENTS0[1].event_current && thread_0_wire$11;
  assign EVENTS0[6].event_current = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && _port_req_valid;
    assign _thread_0_event_syncstate_6_n = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && !_port_req_valid;
  assign EVENTS0[5].event_current = EVENTS0[0].event_current && thread_0_wire$4;
  assign EVENTS0[4].event_current = EVENTS0[2].event_current && thread_0_wire$16;
  assign EVENTS0[3].event_current = EVENTS0[2].event_current && !thread_0_wire$16;
  assign EVENTS0[2].event_current = EVENTS0[1].event_current && !thread_0_wire$11;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$4;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[11].event_current;
  assign _port_done_ack = (EVENTS0[7].event_current || _thread_0_event_syncstate_8_q);
  assign _port_req_ack = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q);
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      current_request_q <= '0;
      noop_q <= '0;
      waiting_q <= '0;
      _thread_0_event_counter_11_1_q <= '0;
      _thread_0_event_counter_10_1_q <= '0;
      _thread_0_event_syncstate_8_q <= '0;
      _thread_0_event_syncstate_6_q <= '0;
    end else begin
      if (EVENTS0[8].event_current) begin
        waiting_q[0 +: 1] <= thread_0_wire$13;
      end
      if (EVENTS0[6].event_current) begin
        waiting_q[0 +: 1] <= thread_0_wire$6;
        current_request_q[0 +: 73] <= thread_0_wire$5;
      end
      if (EVENTS0[4].event_current) begin
        current_request_q[0 +: 8] <= thread_0_wire$20;
      end
      if (EVENTS0[3].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$21;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_11_1_q <= _thread_0_event_counter_11_1_n;
      _thread_0_event_counter_10_1_q <= _thread_0_event_counter_10_1_n;
      _thread_0_event_syncstate_8_q <= _thread_0_event_syncstate_8_n;
      _thread_0_event_syncstate_6_q <= _thread_0_event_syncstate_6_n;
    end
  end
endmodule
