`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  reg [0:0] PI_f_lock_response_ready;
  reg [0:0] PI_f_request_needs_snoop;
  reg [1:0] PI_f_cache_req_msg_1;
  reg [0:0] PI_f_snoop_ready;
  reg [0:0] PI_f_lock_req_valid;
  reg [1:0] PI_f_cache_req_msg_0;
  reg [0:0] PI_f_matching_ack_valid;
  reg [0:0] PI_f_cache_req_valid_0;
  reg [0:0] PI_f_cache_req_valid_1;
  reg [0:0] PI_i_rst_n;
  reg [0:0] PI_f_response_ready;
  reg [0:0] PI_i_clk;
  directory_reachability UUT (
    .f_lock_response_ready(PI_f_lock_response_ready),
    .f_request_needs_snoop(PI_f_request_needs_snoop),
    .f_cache_req_msg_1(PI_f_cache_req_msg_1),
    .f_snoop_ready(PI_f_snoop_ready),
    .f_lock_req_valid(PI_f_lock_req_valid),
    .f_cache_req_msg_0(PI_f_cache_req_msg_0),
    .f_matching_ack_valid(PI_f_matching_ack_valid),
    .f_cache_req_valid_0(PI_f_cache_req_valid_0),
    .f_cache_req_valid_1(PI_f_cache_req_valid_1),
    .i_rst_n(PI_i_rst_n),
    .f_response_ready(PI_f_response_ready),
    .i_clk(PI_i_clk)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$async2sync.\cc:107:execute$144  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$136  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$142  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$148  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$154  = 1'b1;
    UUT.cache_pipeline_busy = 1'b0;
    UUT.client_0_accepted = 1'b0;
    UUT.client_1_accepted = 1'b0;
    UUT.f_both_clients_accepted = 1'b0;
    UUT.f_bus_lock_response_reached = 1'b0;
    UUT.f_direct_grant_reached = 1'b0;
    UUT.f_snoop_ack_grant_reached = 1'b1;
    UUT.lock_pending = 1'b0;
    UUT.snoop_grant_pending = 1'b0;
    UUT.snoop_waiting_for_ack = 1'b0;

    // state 0
    PI_f_lock_response_ready = 1'b0;
    PI_f_request_needs_snoop = 1'b0;
    PI_f_cache_req_msg_1 = 2'b00;
    PI_f_snoop_ready = 1'b0;
    PI_f_lock_req_valid = 1'b0;
    PI_f_cache_req_msg_0 = 2'b00;
    PI_f_matching_ack_valid = 1'b0;
    PI_f_cache_req_valid_0 = 1'b0;
    PI_f_cache_req_valid_1 = 1'b0;
    PI_i_rst_n = 1'b1;
    PI_f_response_ready = 1'b0;
    PI_i_clk = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_f_lock_response_ready <= 1'b0;
      PI_f_request_needs_snoop <= 1'b0;
      PI_f_cache_req_msg_1 <= 2'b00;
      PI_f_snoop_ready <= 1'b0;
      PI_f_lock_req_valid <= 1'b0;
      PI_f_cache_req_msg_0 <= 2'b00;
      PI_f_matching_ack_valid <= 1'b0;
      PI_f_cache_req_valid_0 <= 1'b0;
      PI_f_cache_req_valid_1 <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_response_ready <= 1'b0;
      PI_i_clk <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
