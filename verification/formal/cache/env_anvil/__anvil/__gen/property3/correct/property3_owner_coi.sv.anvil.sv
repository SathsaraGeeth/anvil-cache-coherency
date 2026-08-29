/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module directory_owner_coi (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _cache_req_ack,
  input logic[0:0] _cache_req_valid,
  input logic[1:0] _cache_req_0,
  output logic f_owner_valid, output logic[1:0] f_sharers
);
  logic[0:0] noop_q;
  logic[0:0] owner_q;
  logic[0:0] owner_valid_q;
  logic[1:0] sharers_q;
  assign f_owner_valid = owner_valid_q;
  assign f_sharers = sharers_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[0:0] thread_0_wire$10;
  logic[0:0] thread_0_wire$6;
  logic[0:0] thread_0_wire$4;
  logic[0:0] thread_0_wire$2;
  logic[1:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _cache_req_valid;
  assign thread_0_wire$1 = _cache_req_0;
  assign thread_0_wire$2 = thread_0_wire$1[0 +: 1];
  localparam logic[0:0] thread_0_wire$3 = 1'd1;
  assign thread_0_wire$4 = thread_0_wire$2 == thread_0_wire$3;
  localparam logic[1:0] thread_0_wire$5 = 2'b00;
  assign thread_0_wire$6 = thread_0_wire$1[1 +: 1];
  localparam logic[0:0] thread_0_wire$7 = 1'b1;
  localparam logic[0:0] thread_0_wire$8 = 1'b0;
  localparam logic[1:0] thread_0_wire$9 = 2'b11;
  assign thread_0_wire$10 = noop_q;
  for (genvar i = 0; i < 9; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_6_1_q, _thread_0_event_counter_6_1_n;
  logic _thread_0_event_counter_5_1_q, _thread_0_event_counter_5_1_n;
  logic _thread_0_event_syncstate_3_q, _thread_0_event_syncstate_3_n;
  assign EVENTS0[8].event_current = EVENTS0[3].event_current && !thread_0_wire$4;
  assign EVENTS0[7].event_current = EVENTS0[3].event_current && thread_0_wire$4;
  assign EVENTS0[6].event_current = _thread_0_event_counter_6_1_q;
  assign _thread_0_event_counter_6_1_n = EVENTS0[5].event_current;
  assign EVENTS0[5].event_current = _thread_0_event_counter_5_1_q;
  assign _thread_0_event_counter_5_1_n = EVENTS0[4].event_current;
  assign EVENTS0[4].event_current = EVENTS0[3].event_current || EVENTS0[1].event_current;
  assign EVENTS0[3].event_current = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && _cache_req_valid;
    assign _thread_0_event_syncstate_3_n = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && !_cache_req_valid;
  assign EVENTS0[2].event_current = EVENTS0[0].event_current && thread_0_wire$0;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$0;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[6].event_current;
  assign _cache_req_ack = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q);
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      noop_q <= '0;
      owner_q <= '0;
      owner_valid_q <= '0;
      sharers_q <= '0;
      _thread_0_event_counter_6_1_q <= '0;
      _thread_0_event_counter_5_1_q <= '0;
      _thread_0_event_syncstate_3_q <= '0;
    end else begin
      if (EVENTS0[8].event_current) begin
        sharers_q[0 +: 2] <= thread_0_wire$9;
        owner_valid_q[0 +: 1] <= thread_0_wire$8;
      end
      if (EVENTS0[7].event_current) begin
        owner_valid_q[0 +: 1] <= thread_0_wire$7;
        owner_q[0 +: 1] <= thread_0_wire$6;
        sharers_q[0 +: 2] <= thread_0_wire$5;
      end
      if (EVENTS0[1].event_current) begin
        noop_q[0 +: 1] <= thread_0_wire$10;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_6_1_q <= _thread_0_event_counter_6_1_n;
      _thread_0_event_counter_5_1_q <= _thread_0_event_counter_5_1_n;
      _thread_0_event_syncstate_3_q <= _thread_0_event_syncstate_3_n;
    end
  end
endmodule
