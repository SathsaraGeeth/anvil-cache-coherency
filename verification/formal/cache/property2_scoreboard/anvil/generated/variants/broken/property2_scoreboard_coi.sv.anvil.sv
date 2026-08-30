/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module cache_system_scoreboard_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _cpu0_req_ack,
  input logic[0:0] _cpu0_req_valid,
  input logic[57:0] _cpu0_req_0,
  output logic[0:0] _cpu1_req_ack,
  input logic[0:0] _cpu1_req_valid,
  input logic[57:0] _cpu1_req_0,
  output logic f_cpu0_active, output logic f_cpu1_active,
  output logic[57:0] f_cpu0_line, output logic[57:0] f_cpu1_line
);
  logic[0:0] cpu0_active_q;
  logic[57:0] cpu0_line_q;
  logic[0:0] cpu1_active_q;
  logic[57:0] cpu1_line_q;
  logic[0:0] noop_q;
  assign f_cpu0_active = cpu0_active_q;
  assign f_cpu1_active = cpu1_active_q;
  assign f_cpu0_line = cpu0_line_q;
  assign f_cpu1_line = cpu1_line_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$16;
  logic[57:0] thread_0_wire$14;
  logic[57:0] thread_0_wire$13;
  logic[0:0] thread_0_wire$12;
  logic[0:0] thread_0_wire$11;
  logic[0:0] thread_0_wire$9;
  logic[0:0] thread_0_wire$8;
  logic[57:0] thread_0_wire$6;
  logic[57:0] thread_0_wire$5;
  logic[0:0] thread_0_wire$4;
  logic[0:0] thread_0_wire$3;
  logic[0:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _cpu0_req_valid;
  assign thread_0_wire$1 = cpu0_active_q;
  localparam logic[0:0] thread_0_wire$2 = 1'b0;
  assign thread_0_wire$3 = thread_0_wire$1 == thread_0_wire$2;
  assign thread_0_wire$4 = thread_0_wire$0 && thread_0_wire$3;
  assign thread_0_wire$5 = _cpu0_req_0;
  assign thread_0_wire$6 = thread_0_wire$5[0 +: 58];
  localparam logic[0:0] thread_0_wire$7 = 1'b1;
  assign thread_0_wire$8 = _cpu1_req_valid;
  assign thread_0_wire$9 = cpu1_active_q;
  localparam logic[0:0] thread_0_wire$10 = 1'b0;
  assign thread_0_wire$11 = thread_0_wire$9 == thread_0_wire$10;
  assign thread_0_wire$12 = thread_0_wire$8 && thread_0_wire$11;
  assign thread_0_wire$13 = _cpu1_req_0;
  assign thread_0_wire$14 = thread_0_wire$13[0 +: 58];
  localparam logic[0:0] thread_0_wire$15 = 1'b1;
  assign thread_0_wire$16 = noop_q;
  for (genvar i = 0; i < 10; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_9_1_q, _thread_0_event_counter_9_1_n;
  logic _thread_0_event_counter_8_1_q, _thread_0_event_counter_8_1_n;
  logic _thread_0_event_syncstate_6_q, _thread_0_event_syncstate_6_n;
  logic _thread_0_event_syncstate_2_q, _thread_0_event_syncstate_2_n;
  assign EVENTS0[9].event_current = _thread_0_event_counter_9_1_q;
  assign _thread_0_event_counter_9_1_n = EVENTS0[8].event_current;
  assign EVENTS0[8].event_current = _thread_0_event_counter_8_1_q;
  assign _thread_0_event_counter_8_1_n = EVENTS0[7].event_current;
  assign EVENTS0[7].event_current = EVENTS0[6].event_current || EVENTS0[4].event_current || EVENTS0[2].event_current;
  assign EVENTS0[6].event_current = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && _cpu1_req_valid;
    assign _thread_0_event_syncstate_6_n = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && !_cpu1_req_valid;
  assign EVENTS0[5].event_current = EVENTS0[3].event_current && thread_0_wire$12;
  assign EVENTS0[4].event_current = EVENTS0[3].event_current && !thread_0_wire$12;
  assign EVENTS0[3].event_current = EVENTS0[0].event_current && !thread_0_wire$4;
  assign EVENTS0[2].event_current = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && _cpu0_req_valid;
    assign _thread_0_event_syncstate_2_n = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && !_cpu0_req_valid;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && thread_0_wire$4;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[9].event_current;
  assign _cpu0_req_ack = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q);
  assign _cpu1_req_ack = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q);
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      cpu0_active_q <= '0;
      cpu0_line_q <= '0;
      cpu1_active_q <= '0;
      cpu1_line_q <= '0;
      noop_q <= '0;
      _thread_0_event_counter_9_1_q <= '0;
      _thread_0_event_counter_8_1_q <= '0;
      _thread_0_event_syncstate_6_q <= '0;
      _thread_0_event_syncstate_2_q <= '0;
    end else begin
      if (EVENTS0[6].event_current) begin
        cpu1_active_q[0 +: 1] <= thread_0_wire$15;
        cpu1_line_q[0 +: 58] <= thread_0_wire$14;
      end
      if (EVENTS0[4].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$16;
      end
      if (EVENTS0[2].event_current) begin
        cpu0_active_q[0 +: 1] <= thread_0_wire$7;
        cpu0_line_q[0 +: 58] <= thread_0_wire$6;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_9_1_q <= _thread_0_event_counter_9_1_n;
      _thread_0_event_counter_8_1_q <= _thread_0_event_counter_8_1_n;
      _thread_0_event_syncstate_6_q <= _thread_0_event_syncstate_6_n;
      _thread_0_event_syncstate_2_q <= _thread_0_event_syncstate_2_n;
    end
  end
endmodule
