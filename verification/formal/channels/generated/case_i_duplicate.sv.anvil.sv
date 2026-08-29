/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module imem (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _ep_req_ack,
  input logic[0:0] _ep_req_valid,
  input logic[7:0] _ep_req_0,
  input logic[0:0] _ep_rsp_ack,
  output logic[0:0] _ep_rsp_valid,
  output logic[7:0] _ep_rsp_0
);
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[7:0] thread_0_wire$0;
  assign thread_0_wire$0 = _ep_req_0;
  localparam logic[7:0] thread_0_wire$1 = 8'h2a;
  localparam logic[7:0] thread_0_wire$2 = 8'h2a;
  for (genvar i = 0; i < 5; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic[2:0] _thread_0_event_counter_4_q, _thread_0_event_counter_4_n;
  logic _thread_0_event_syncstate_3_q, _thread_0_event_syncstate_3_n;
  logic _thread_0_event_syncstate_2_q, _thread_0_event_syncstate_2_n;
  logic _thread_0_event_syncstate_1_q, _thread_0_event_syncstate_1_n;
  assign EVENTS0[4].event_current = _thread_0_event_counter_4_q == 3'd5;
    assign _thread_0_event_counter_4_n = EVENTS0[3].event_current ? 3'd1 : EVENTS0[4].event_current ? '0 : _thread_0_event_counter_4_q ? (_thread_0_event_counter_4_q + 3'd1) : _thread_0_event_counter_4_q;
  assign EVENTS0[3].event_current = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && _ep_rsp_ack;
    assign _thread_0_event_syncstate_3_n = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && !_ep_rsp_ack;
  assign EVENTS0[2].event_current = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && _ep_rsp_ack;
    assign _thread_0_event_syncstate_2_n = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && !_ep_rsp_ack;
  assign EVENTS0[1].event_current = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q) && _ep_req_valid;
    assign _thread_0_event_syncstate_1_n = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q) && !_ep_req_valid;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[4].event_current;
  assign _ep_req_ack = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q);
  assign _ep_rsp_valid = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) || (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q);
  logic[0:0] _ep_rsp_valid_selector_q, _ep_rsp_valid_selector_n;
  assign _ep_rsp_0 = (_ep_rsp_valid_selector_n == 1'd0) ? thread_0_wire$1 : (_ep_rsp_valid_selector_n == 1'd1) ? thread_0_wire$2 : '0;
  always_comb begin: _thread_0_selector
    _ep_rsp_valid_selector_n = _ep_rsp_valid_selector_q;
    if ((EVENTS0[1].event_current || _thread_0_event_syncstate_2_q)) _ep_rsp_valid_selector_n = 1'd0;
    if ((EVENTS0[2].event_current || _thread_0_event_syncstate_3_q)) _ep_rsp_valid_selector_n = 1'd1;
  end
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_selector_trans
    if (~rst_ni) begin
      _ep_rsp_valid_selector_q <= '0;
    end else begin
      _ep_rsp_valid_selector_q <= _ep_rsp_valid_selector_n;
    end
  end
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      _thread_0_event_counter_4_q <= '0;
      _thread_0_event_syncstate_3_q <= '0;
      _thread_0_event_syncstate_2_q <= '0;
      _thread_0_event_syncstate_1_q <= '0;
    end else begin
      _init_0 <= 1'b0;
      _thread_0_event_counter_4_q <= _thread_0_event_counter_4_n;
      _thread_0_event_syncstate_3_q <= _thread_0_event_syncstate_3_n;
      _thread_0_event_syncstate_2_q <= _thread_0_event_syncstate_2_n;
      _thread_0_event_syncstate_1_q <= _thread_0_event_syncstate_1_n;
    end
  end
endmodule
module case_i_duplicate (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni
);
  logic[0:0] _memory_req_ack;
  logic[0:0] _memory_req_valid;
  logic[7:0] _memory_req_0;
  logic[0:0] _memory_rsp_ack;
  logic[0:0] _memory_rsp_valid;
  logic[7:0] _memory_rsp_0;
  imem _spawn_0 (
    .clk_i,
    .rst_ni
    ,._ep_rsp_valid (_memory_rsp_valid)
    ,._ep_rsp_ack (_memory_rsp_ack)
    ,._ep_rsp_0 (_memory_rsp_0)
    ,._ep_req_valid (_memory_req_valid)
    ,._ep_req_ack (_memory_req_ack)
    ,._ep_req_0 (_memory_req_0)
  );
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[7:0] thread_0_wire$1;
  localparam logic[7:0] thread_0_wire$0 = 8'h2a;
  assign thread_0_wire$1 = _memory_rsp_0;
  for (genvar i = 0; i < 4; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic[2:0] _thread_0_event_counter_3_q, _thread_0_event_counter_3_n;
  logic _thread_0_event_syncstate_2_q, _thread_0_event_syncstate_2_n;
  logic _thread_0_event_syncstate_1_q, _thread_0_event_syncstate_1_n;
  assign EVENTS0[3].event_current = _thread_0_event_counter_3_q == 3'd5;
    assign _thread_0_event_counter_3_n = EVENTS0[2].event_current ? 3'd1 : EVENTS0[3].event_current ? '0 : _thread_0_event_counter_3_q ? (_thread_0_event_counter_3_q + 3'd1) : _thread_0_event_counter_3_q;
  assign EVENTS0[2].event_current = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && _memory_rsp_valid;
    assign _thread_0_event_syncstate_2_n = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && !_memory_rsp_valid;
  assign EVENTS0[1].event_current = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q) && _memory_req_ack;
    assign _thread_0_event_syncstate_1_n = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q) && !_memory_req_ack;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[3].event_current;
  assign _memory_rsp_ack = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q);
  assign _memory_req_valid = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q);
  assign _memory_req_0 = thread_0_wire$0;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      _thread_0_event_counter_3_q <= '0;
      _thread_0_event_syncstate_2_q <= '0;
      _thread_0_event_syncstate_1_q <= '0;
    end else begin
      _init_0 <= 1'b0;
      _thread_0_event_counter_3_q <= _thread_0_event_counter_3_n;
      _thread_0_event_syncstate_2_q <= _thread_0_event_syncstate_2_n;
      _thread_0_event_syncstate_1_q <= _thread_0_event_syncstate_1_n;
    end
  end
endmodule
