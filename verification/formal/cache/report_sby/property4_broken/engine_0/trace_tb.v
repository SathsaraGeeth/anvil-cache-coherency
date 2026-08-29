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
  reg [7:0] PI_f_req_trans_id;
  reg [0:0] PI_f_ack_src;
  reg [0:0] PI_f_ack_valid;
  reg [0:0] PI_f_wait_valid;
  reg [0:0] PI_i_clk;
  reg [0:0] PI_f_req_src;
  reg [0:0] PI_i_rst_n;
  reg [63:0] PI_f_req_addr;
  reg [63:0] PI_f_ack_addr;
  reg [7:0] PI_f_ack_trans_id;
  reg [0:0] PI_f_ack_requester;
  directory_ack_match UUT (
    .f_req_trans_id(PI_f_req_trans_id),
    .f_ack_src(PI_f_ack_src),
    .f_ack_valid(PI_f_ack_valid),
    .f_wait_valid(PI_f_wait_valid),
    .i_clk(PI_i_clk),
    .f_req_src(PI_f_req_src),
    .i_rst_n(PI_i_rst_n),
    .f_req_addr(PI_f_req_addr),
    .f_ack_addr(PI_f_ack_addr),
    .f_ack_trans_id(PI_f_ack_trans_id),
    .f_ack_requester(PI_f_ack_requester)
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
    // UUT.$auto$async2sync.\cc:107:execute$24  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$30  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$28  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$34  = 1'b1;
    UUT._witness_.anyinit_driver_dut_r_formal_conflicting_grant = 1'b0;
    UUT._witness_.anyinit_past_158 = 1'b0;
    UUT._witness_.anyinit_past_163 = 1'b0;
    UUT.symbiyosys_ack_past_valid = 1'b0;

    // state 0
    PI_f_req_trans_id = 8'b00000000;
    PI_f_ack_src = 1'b0;
    PI_f_ack_valid = 1'b0;
    PI_f_wait_valid = 1'b0;
    PI_i_clk = 1'b0;
    PI_f_req_src = 1'b0;
    PI_i_rst_n = 1'b0;
    PI_f_req_addr = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    PI_f_ack_addr = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    PI_f_ack_trans_id = 8'b00000000;
    PI_f_ack_requester = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_f_req_trans_id <= 8'b11111111;
      PI_f_ack_src <= 1'b1;
      PI_f_ack_valid <= 1'b1;
      PI_f_wait_valid <= 1'b1;
      PI_i_clk <= 1'b0;
      PI_f_req_src <= 1'b1;
      PI_i_rst_n <= 1'b1;
      PI_f_req_addr <= 64'b1111111111111111111111111111111111111111111111111111111111111111;
      PI_f_ack_addr <= 64'b1111111111111111111111111111111111111111111111111111111111111111;
      PI_f_ack_trans_id <= 8'b11111111;
      PI_f_ack_requester <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_f_req_trans_id <= 8'b00000000;
      PI_f_ack_src <= 1'b0;
      PI_f_ack_valid <= 1'b0;
      PI_f_wait_valid <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_req_src <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_req_addr <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_ack_addr <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_ack_trans_id <= 8'b00000000;
      PI_f_ack_requester <= 1'b0;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
