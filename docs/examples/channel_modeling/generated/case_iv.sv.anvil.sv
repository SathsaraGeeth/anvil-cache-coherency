/* verilator lint_off UNOPTFLAT */
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHCONCAT */
module imem (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  output logic[0:0] _memory_req_ack,
  input logic[0:0] _memory_req_valid,
  input logic[7:0] _memory_req_0,
  input logic[0:0] _memory_rsp_ack,
  output logic[0:0] _memory_rsp_valid,
  output logic[7:0] _memory_rsp_0
);
  logic[7:0] response_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[7:0] thread_0_wire$1;
  logic[7:0] thread_0_wire$0;
  assign thread_0_wire$0 = _memory_req_0;
  assign thread_0_wire$1 = response_q;
  for (genvar i = 0; i < 5; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_4_1_q, _thread_0_event_counter_4_1_n;
  logic _thread_0_event_syncstate_3_q, _thread_0_event_syncstate_3_n;
  logic _thread_0_event_counter_2_1_q, _thread_0_event_counter_2_1_n;
  logic _thread_0_event_syncstate_1_q, _thread_0_event_syncstate_1_n;
  assign EVENTS0[4].event_current = _thread_0_event_counter_4_1_q;
  assign _thread_0_event_counter_4_1_n = EVENTS0[3].event_current;
  assign EVENTS0[3].event_current = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && _memory_rsp_ack;
    assign _thread_0_event_syncstate_3_n = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q) && !_memory_rsp_ack;
  assign EVENTS0[2].event_current = _thread_0_event_counter_2_1_q;
  assign _thread_0_event_counter_2_1_n = EVENTS0[1].event_current;
  assign EVENTS0[1].event_current = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q) && _memory_req_valid;
    assign _thread_0_event_syncstate_1_n = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q) && !_memory_req_valid;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[4].event_current;
  assign _memory_req_ack = (EVENTS0[0].event_current || _thread_0_event_syncstate_1_q);
  assign _memory_rsp_valid = (EVENTS0[2].event_current || _thread_0_event_syncstate_3_q);
  assign _memory_rsp_0 = thread_0_wire$1;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      response_q <= '0;
      _thread_0_event_counter_4_1_q <= '0;
      _thread_0_event_syncstate_3_q <= '0;
      _thread_0_event_counter_2_1_q <= '0;
      _thread_0_event_syncstate_1_q <= '0;
    end else begin
      if (EVENTS0[1].event_current) begin
        response_q[0 +: 8] <= thread_0_wire$0;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_4_1_q <= _thread_0_event_counter_4_1_n;
      _thread_0_event_syncstate_3_q <= _thread_0_event_syncstate_3_n;
      _thread_0_event_counter_2_1_q <= _thread_0_event_counter_2_1_n;
      _thread_0_event_syncstate_1_q <= _thread_0_event_syncstate_1_n;
    end
  end
endmodule
module fetcher (
  input logic[0:0] clk_i,
  input logic[0:0] rst_ni,
  input logic[0:0] _memory_req_ack,
  output logic[0:0] _memory_req_valid,
  output logic[7:0] _memory_req_0,
  output logic[0:0] _memory_rsp_ack,
  input logic[0:0] _memory_rsp_valid,
  input logic[7:0] _memory_rsp_0
);
  logic[7:0] next_request_q;
  logic[7:0] req_data_q;
  logic[0:0] req_full_q;
  logic[7:0] req_output_q;
  logic[7:0] rsp_data_q;
  logic[0:0] rsp_full_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[7:0] thread_0_wire$18;
  logic[7:0] thread_0_wire$16;
  logic[7:0] thread_0_wire$15;
  logic[0:0] thread_0_wire$13;
  logic[7:0] thread_0_wire$12;
  logic[7:0] thread_0_wire$11;
  logic[0:0] thread_0_wire$10;
  logic[0:0] thread_0_wire$8;
  logic[7:0] thread_0_wire$6;
  logic[0:0] thread_0_wire$5;
  logic[0:0] thread_0_wire$3;
  logic[7:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _memory_rsp_valid;
  assign thread_0_wire$1 = _memory_rsp_0;
  localparam logic[0:0] thread_0_wire$2 = 1'b1;
  assign thread_0_wire$3 = rsp_full_q;
  localparam logic[0:0] thread_0_wire$4 = 1'b1;
  assign thread_0_wire$5 = thread_0_wire$3 == thread_0_wire$4;
  assign thread_0_wire$6 = rsp_data_q;
  localparam logic[0:0] thread_0_wire$7 = 1'b0;
  assign thread_0_wire$8 = req_full_q;
  localparam logic[0:0] thread_0_wire$9 = 1'b1;
  assign thread_0_wire$10 = thread_0_wire$8 == thread_0_wire$9;
  assign thread_0_wire$11 = req_data_q;
  assign thread_0_wire$12 = req_output_q;
  assign thread_0_wire$13 = _memory_req_ack;
  localparam logic[0:0] thread_0_wire$14 = 1'b0;
  assign thread_0_wire$15 = next_request_q;
  assign thread_0_wire$16 = next_request_q;
  localparam logic[7:0] thread_0_wire$17 = 8'd1;
  assign thread_0_wire$18 = thread_0_wire$16 + thread_0_wire$17;
  localparam logic[0:0] thread_0_wire$19 = 1'b1;
  for (genvar i = 0; i < 12; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_10_1_q, _thread_0_event_counter_10_1_n;
  logic _thread_0_event_counter_8_1_q, _thread_0_event_counter_8_1_n;
  logic _thread_0_event_syncstate_2_q, _thread_0_event_syncstate_2_n;
  assign EVENTS0[11].event_current = EVENTS0[8].event_current && thread_0_wire$13;
  assign EVENTS0[10].event_current = _thread_0_event_counter_10_1_q;
  assign _thread_0_event_counter_10_1_n = EVENTS0[9].event_current;
  assign EVENTS0[9].event_current = EVENTS0[8].event_current || EVENTS0[6].event_current || EVENTS0[4].event_current || EVENTS0[2].event_current;
  assign EVENTS0[8].event_current = _thread_0_event_counter_8_1_q;
  assign _thread_0_event_counter_8_1_n = EVENTS0[7].event_current;
  assign EVENTS0[7].event_current = EVENTS0[5].event_current && thread_0_wire$10;
  assign EVENTS0[6].event_current = EVENTS0[5].event_current && !thread_0_wire$10;
  assign EVENTS0[5].event_current = EVENTS0[3].event_current && !thread_0_wire$5;
  assign EVENTS0[4].event_current = EVENTS0[3].event_current && thread_0_wire$5;
  assign EVENTS0[3].event_current = EVENTS0[0].event_current && !thread_0_wire$0;
  assign EVENTS0[2].event_current = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && _memory_rsp_valid;
    assign _thread_0_event_syncstate_2_n = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q) && !_memory_rsp_valid;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && thread_0_wire$0;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[10].event_current;
  assign _memory_rsp_ack = (EVENTS0[1].event_current || _thread_0_event_syncstate_2_q);
  assign _memory_req_valid = EVENTS0[11].event_current;
  assign _memory_req_0 = thread_0_wire$12;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      next_request_q <= '0;
      req_data_q <= '0;
      req_full_q <= '0;
      req_output_q <= '0;
      rsp_data_q <= '0;
      rsp_full_q <= '0;
      _thread_0_event_counter_10_1_q <= '0;
      _thread_0_event_counter_8_1_q <= '0;
      _thread_0_event_syncstate_2_q <= '0;
    end else begin
      if (EVENTS0[11].event_current) begin
        req_full_q[0 +: 1] <= thread_0_wire$14;
      end
      if (EVENTS0[7].event_current) begin
        req_output_q[0 +: 8] <= thread_0_wire$11;
      end
      if (EVENTS0[6].event_current) begin
        req_full_q[0 +: 1] <= thread_0_wire$19;
        next_request_q[0 +: 8] <= thread_0_wire$18;
        req_data_q[0 +: 8] <= thread_0_wire$15;
      end
      if (EVENTS0[4].event_current) begin
        rsp_full_q[0 +: 1] <= thread_0_wire$7;
        $display("rsp=%h", thread_0_wire$6);
      end
      if (EVENTS0[2].event_current) begin
        rsp_full_q[0 +: 1] <= thread_0_wire$2;
        rsp_data_q[0 +: 8] <= thread_0_wire$1;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_10_1_q <= _thread_0_event_counter_10_1_n;
      _thread_0_event_counter_8_1_q <= _thread_0_event_counter_8_1_n;
      _thread_0_event_syncstate_2_q <= _thread_0_event_syncstate_2_n;
    end
  end
endmodule
module case_iv (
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
    ,._memory_rsp_valid (_memory_rsp_valid)
    ,._memory_rsp_ack (_memory_rsp_ack)
    ,._memory_rsp_0 (_memory_rsp_0)
    ,._memory_req_valid (_memory_req_valid)
    ,._memory_req_ack (_memory_req_ack)
    ,._memory_req_0 (_memory_req_0)
  );
  fetcher _spawn_1 (
    .clk_i,
    .rst_ni
    ,._memory_rsp_valid (_memory_rsp_valid)
    ,._memory_rsp_ack (_memory_rsp_ack)
    ,._memory_rsp_0 (_memory_rsp_0)
    ,._memory_req_valid (_memory_req_valid)
    ,._memory_req_ack (_memory_req_ack)
    ,._memory_req_0 (_memory_req_0)
  );
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  for (genvar i = 0; i < 2; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_1_1_q, _thread_0_event_counter_1_1_n;
  assign EVENTS0[1].event_current = _thread_0_event_counter_1_1_q;
  assign _thread_0_event_counter_1_1_n = EVENTS0[0].event_current;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[1].event_current;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      _thread_0_event_counter_1_1_q <= '0;
    end else begin
      _init_0 <= 1'b0;
      _thread_0_event_counter_1_1_q <= _thread_0_event_counter_1_1_n;
    end
  end
endmodule
