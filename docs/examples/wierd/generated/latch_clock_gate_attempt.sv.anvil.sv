/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module latch_clock_gate_attempt (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni
);
  logic[0:0] gate_enable_latched_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$2;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = gate_enable_latched_q;
  localparam logic[0:0] thread_0_wire$1 = 1'b0;
  assign thread_0_wire$2 = thread_0_wire$0 == thread_0_wire$1;
  localparam logic[0:0] thread_0_wire$3 = 1'b1;
  for (genvar i = 0; i < 6; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_5_1_q, _thread_0_event_counter_5_1_n;
  logic _thread_0_event_counter_3_1_q, _thread_0_event_counter_3_1_n;
  assign EVENTS0[5].event_current = _thread_0_event_counter_5_1_q;
  assign _thread_0_event_counter_5_1_n = EVENTS0[4].event_current;
  assign EVENTS0[4].event_current = EVENTS0[3].event_current || EVENTS0[1].event_current;
  assign EVENTS0[3].event_current = _thread_0_event_counter_3_1_q;
  assign _thread_0_event_counter_3_1_n = EVENTS0[2].event_current;
  assign EVENTS0[2].event_current = EVENTS0[0].event_current && thread_0_wire$2;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$2;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[5].event_current;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      gate_enable_latched_q <= '0;
      _thread_0_event_counter_5_1_q <= '0;
      _thread_0_event_counter_3_1_q <= '0;
    end else begin
      if (EVENTS0[2].event_current) begin
        gate_enable_latched_q[0 +: 1] <= thread_0_wire$3;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_5_1_q <= _thread_0_event_counter_5_1_n;
      _thread_0_event_counter_3_1_q <= _thread_0_event_counter_3_1_n;
    end
  end
endmodule
