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
  logic[7:0] req0_q;
  logic[7:0] req1_q;
  logic[7:0] req2_q;
  logic[7:0] req3_q;
  logic[2:0] req_count_q;
  logic[7:0] req_output_q;
  logic[7:0] rsp0_q;
  logic[7:0] rsp1_q;
  logic[7:0] rsp2_q;
  logic[7:0] rsp3_q;
  logic[2:0] rsp_count_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _proc_transition
    if (~rst_ni) begin
    end
  end
  logic[7:0] thread_0_wire$53;
  logic[7:0] thread_0_wire$51;
  logic[7:0] thread_0_wire$50;
  logic[2:0] thread_0_wire$49;
  logic[2:0] thread_0_wire$47;
  logic[7:0] thread_0_wire$46;
  logic[7:0] thread_0_wire$44;
  logic[7:0] thread_0_wire$43;
  logic[7:0] thread_0_wire$42;
  logic[0:0] thread_0_wire$41;
  logic[2:0] thread_0_wire$39;
  logic[7:0] thread_0_wire$38;
  logic[0:0] thread_0_wire$37;
  logic[2:0] thread_0_wire$35;
  logic[2:0] thread_0_wire$34;
  logic[2:0] thread_0_wire$32;
  logic[7:0] thread_0_wire$31;
  logic[7:0] thread_0_wire$30;
  logic[7:0] thread_0_wire$29;
  logic[0:0] thread_0_wire$28;
  logic[7:0] thread_0_wire$27;
  logic[7:0] thread_0_wire$26;
  logic[0:0] thread_0_wire$25;
  logic[2:0] thread_0_wire$23;
  logic[2:0] thread_0_wire$22;
  logic[2:0] thread_0_wire$20;
  logic[7:0] thread_0_wire$19;
  logic[7:0] thread_0_wire$18;
  logic[7:0] thread_0_wire$17;
  logic[0:0] thread_0_wire$16;
  logic[2:0] thread_0_wire$14;
  logic[2:0] thread_0_wire$13;
  logic[2:0] thread_0_wire$11;
  logic[0:0] thread_0_wire$10;
  logic[2:0] thread_0_wire$8;
  logic[0:0] thread_0_wire$7;
  logic[2:0] thread_0_wire$5;
  logic[0:0] thread_0_wire$4;
  logic[2:0] thread_0_wire$2;
  logic[7:0] thread_0_wire$1;
  logic[0:0] thread_0_wire$0;
  assign thread_0_wire$0 = _memory_rsp_valid;
  assign thread_0_wire$1 = _memory_rsp_0;
  assign thread_0_wire$2 = rsp_count_q;
  localparam logic[2:0] thread_0_wire$3 = 3'd0;
  assign thread_0_wire$4 = thread_0_wire$2 == thread_0_wire$3;
  assign thread_0_wire$5 = rsp_count_q;
  localparam logic[2:0] thread_0_wire$6 = 3'd1;
  assign thread_0_wire$7 = thread_0_wire$5 == thread_0_wire$6;
  assign thread_0_wire$8 = rsp_count_q;
  localparam logic[2:0] thread_0_wire$9 = 3'd2;
  assign thread_0_wire$10 = thread_0_wire$8 == thread_0_wire$9;
  assign thread_0_wire$11 = rsp_count_q;
  localparam logic[2:0] thread_0_wire$12 = 3'd1;
  assign thread_0_wire$13 = thread_0_wire$11 + thread_0_wire$12;
  assign thread_0_wire$14 = rsp_count_q;
  localparam logic[2:0] thread_0_wire$15 = 3'd0;
  assign thread_0_wire$16 = thread_0_wire$14 != thread_0_wire$15;
  assign thread_0_wire$17 = rsp1_q;
  assign thread_0_wire$18 = rsp2_q;
  assign thread_0_wire$19 = rsp3_q;
  assign thread_0_wire$20 = rsp_count_q;
  localparam logic[2:0] thread_0_wire$21 = 3'd1;
  assign thread_0_wire$22 = thread_0_wire$20 - thread_0_wire$21;
  assign thread_0_wire$23 = req_count_q;
  localparam logic[2:0] thread_0_wire$24 = 3'd0;
  assign thread_0_wire$25 = thread_0_wire$23 != thread_0_wire$24;
  assign thread_0_wire$26 = req0_q;
  assign thread_0_wire$27 = req_output_q;
  assign thread_0_wire$28 = _memory_req_ack;
  assign thread_0_wire$29 = req1_q;
  assign thread_0_wire$30 = req2_q;
  assign thread_0_wire$31 = req3_q;
  assign thread_0_wire$32 = req_count_q;
  localparam logic[2:0] thread_0_wire$33 = 3'd1;
  assign thread_0_wire$34 = thread_0_wire$32 - thread_0_wire$33;
  assign thread_0_wire$35 = req_count_q;
  localparam logic[2:0] thread_0_wire$36 = 3'd1;
  assign thread_0_wire$37 = thread_0_wire$35 == thread_0_wire$36;
  assign thread_0_wire$38 = next_request_q;
  assign thread_0_wire$39 = req_count_q;
  localparam logic[2:0] thread_0_wire$40 = 3'd2;
  assign thread_0_wire$41 = thread_0_wire$39 == thread_0_wire$40;
  assign thread_0_wire$42 = next_request_q;
  assign thread_0_wire$43 = next_request_q;
  assign thread_0_wire$44 = next_request_q;
  localparam logic[7:0] thread_0_wire$45 = 8'd1;
  assign thread_0_wire$46 = thread_0_wire$44 + thread_0_wire$45;
  assign thread_0_wire$47 = req_count_q;
  localparam logic[2:0] thread_0_wire$48 = 3'd1;
  assign thread_0_wire$49 = thread_0_wire$47 + thread_0_wire$48;
  assign thread_0_wire$50 = next_request_q;
  assign thread_0_wire$51 = next_request_q;
  localparam logic[7:0] thread_0_wire$52 = 8'd1;
  assign thread_0_wire$53 = thread_0_wire$51 + thread_0_wire$52;
  localparam logic[2:0] thread_0_wire$54 = 3'd1;
  for (genvar i = 0; i < 23; i ++) begin : EVENTS0
    logic event_current;
    end
  logic _init_0;
  logic _thread_0_event_counter_10_1_q, _thread_0_event_counter_10_1_n;
  logic _thread_0_event_counter_8_1_q, _thread_0_event_counter_8_1_n;
  logic _thread_0_event_syncstate_6_q, _thread_0_event_syncstate_6_n;
  assign EVENTS0[22].event_current = EVENTS0[20].event_current && !thread_0_wire$41;
  assign EVENTS0[21].event_current = EVENTS0[20].event_current && thread_0_wire$41;
  assign EVENTS0[20].event_current = EVENTS0[18].event_current && !thread_0_wire$37;
  assign EVENTS0[19].event_current = EVENTS0[18].event_current && thread_0_wire$37;
  assign EVENTS0[18].event_current = EVENTS0[8].event_current && !thread_0_wire$28;
  assign EVENTS0[17].event_current = EVENTS0[15].event_current && !thread_0_wire$10;
  assign EVENTS0[16].event_current = EVENTS0[15].event_current && thread_0_wire$10;
  assign EVENTS0[15].event_current = EVENTS0[13].event_current && !thread_0_wire$7;
  assign EVENTS0[14].event_current = EVENTS0[13].event_current && thread_0_wire$7;
  assign EVENTS0[13].event_current = EVENTS0[6].event_current && !thread_0_wire$4;
  assign EVENTS0[12].event_current = EVENTS0[6].event_current && thread_0_wire$4;
  assign EVENTS0[11].event_current = EVENTS0[8].event_current && thread_0_wire$28;
  assign EVENTS0[10].event_current = _thread_0_event_counter_10_1_q;
  assign _thread_0_event_counter_10_1_n = EVENTS0[9].event_current;
  assign EVENTS0[9].event_current = EVENTS0[8].event_current || EVENTS0[6].event_current || EVENTS0[4].event_current || EVENTS0[2].event_current;
  assign EVENTS0[8].event_current = _thread_0_event_counter_8_1_q;
  assign _thread_0_event_counter_8_1_n = EVENTS0[7].event_current;
  assign EVENTS0[7].event_current = EVENTS0[3].event_current && thread_0_wire$25;
  assign EVENTS0[6].event_current = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && _memory_rsp_valid;
    assign _thread_0_event_syncstate_6_n = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q) && !_memory_rsp_valid;
  assign EVENTS0[5].event_current = EVENTS0[0].event_current && thread_0_wire$0;
  assign EVENTS0[4].event_current = EVENTS0[3].event_current && !thread_0_wire$25;
  assign EVENTS0[3].event_current = EVENTS0[1].event_current && !thread_0_wire$16;
  assign EVENTS0[2].event_current = EVENTS0[1].event_current && thread_0_wire$16;
  assign EVENTS0[1].event_current = EVENTS0[0].event_current && !thread_0_wire$0;
  assign EVENTS0[0].event_current = _init_0 || EVENTS0[10].event_current;
  assign _memory_rsp_ack = (EVENTS0[5].event_current || _thread_0_event_syncstate_6_q);
  assign _memory_req_valid = EVENTS0[11].event_current;
  assign _memory_req_0 = thread_0_wire$27;
  always_ff @(posedge clk_i or negedge rst_ni) begin : _thread_0_st_transition
    if (~rst_ni) begin
      _init_0 <= 1'b1;
      next_request_q <= '0;
      req0_q <= '0;
      req1_q <= '0;
      req2_q <= '0;
      req3_q <= '0;
      req_count_q <= '0;
      req_output_q <= '0;
      rsp0_q <= '0;
      rsp1_q <= '0;
      rsp2_q <= '0;
      rsp3_q <= '0;
      rsp_count_q <= '0;
      _thread_0_event_counter_10_1_q <= '0;
      _thread_0_event_counter_8_1_q <= '0;
      _thread_0_event_syncstate_6_q <= '0;
    end else begin
      if (EVENTS0[22].event_current) begin
        req3_q[0 +: 8] <= thread_0_wire$43;
      end
      if (EVENTS0[21].event_current) begin
        req2_q[0 +: 8] <= thread_0_wire$42;
      end
      if (EVENTS0[19].event_current) begin
        req1_q[0 +: 8] <= thread_0_wire$38;
      end
      if (EVENTS0[18].event_current) begin
        req_count_q[0 +: 3] <= thread_0_wire$49;
        next_request_q[0 +: 8] <= thread_0_wire$46;
      end
      if (EVENTS0[17].event_current) begin
        rsp3_q[0 +: 8] <= thread_0_wire$1;
      end
      if (EVENTS0[16].event_current) begin
        rsp2_q[0 +: 8] <= thread_0_wire$1;
      end
      if (EVENTS0[14].event_current) begin
        rsp1_q[0 +: 8] <= thread_0_wire$1;
      end
      if (EVENTS0[12].event_current) begin
        rsp0_q[0 +: 8] <= thread_0_wire$1;
      end
      if (EVENTS0[11].event_current) begin
        req_count_q[0 +: 3] <= thread_0_wire$34;
        req2_q[0 +: 8] <= thread_0_wire$31;
        req1_q[0 +: 8] <= thread_0_wire$30;
        req0_q[0 +: 8] <= thread_0_wire$29;
      end
      if (EVENTS0[7].event_current) begin
        req_output_q[0 +: 8] <= thread_0_wire$26;
      end
      if (EVENTS0[6].event_current) begin
        rsp_count_q[0 +: 3] <= thread_0_wire$13;
      end
      if (EVENTS0[4].event_current) begin
        req_count_q[0 +: 3] <= thread_0_wire$54;
        next_request_q[0 +: 8] <= thread_0_wire$53;
        req0_q[0 +: 8] <= thread_0_wire$50;
      end
      if (EVENTS0[2].event_current) begin
        rsp_count_q[0 +: 3] <= thread_0_wire$22;
        rsp2_q[0 +: 8] <= thread_0_wire$19;
        rsp1_q[0 +: 8] <= thread_0_wire$18;
        rsp0_q[0 +: 8] <= thread_0_wire$17;
      end
      _init_0 <= 1'b0;
      _thread_0_event_counter_10_1_q <= _thread_0_event_counter_10_1_n;
      _thread_0_event_counter_8_1_q <= _thread_0_event_counter_8_1_n;
      _thread_0_event_syncstate_6_q <= _thread_0_event_syncstate_6_n;
    end
  end
endmodule
module case_ii_capacity (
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
