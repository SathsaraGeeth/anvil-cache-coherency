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
  reg [0:0] PI_i_clk;
  reg [1:0] PI_f_req_msg_0;
  reg [0:0] PI_f_req_valid_0;
  reg [0:0] PI_f_owner_valid;
  reg [1:0] PI_f_sharers;
  reg [1:0] PI_f_req_msg_1;
  reg [0:0] PI_f_req_valid_1;
  reg [0:0] PI_i_rst_n;
  directory_exclusive_owner UUT (
    .i_clk(PI_i_clk),
    .f_req_msg_0(PI_f_req_msg_0),
    .f_req_valid_0(PI_f_req_valid_0),
    .f_owner_valid(PI_f_owner_valid),
    .f_sharers(PI_f_sharers),
    .f_req_msg_1(PI_f_req_msg_1),
    .f_req_valid_1(PI_f_req_valid_1),
    .i_rst_n(PI_i_rst_n)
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
    // UUT.$auto$async2sync.\cc:107:execute$172  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$176  = 1'b1;

    // state 0
    PI_i_clk = 1'b0;
    PI_f_req_msg_0 = 2'b01;
    PI_f_req_valid_0 = 1'b1;
    PI_f_owner_valid = 1'b0;
    PI_f_sharers = 2'b01;
    PI_f_req_msg_1 = 2'b00;
    PI_f_req_valid_1 = 1'b0;
    PI_i_rst_n = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_i_clk <= 1'b0;
      PI_f_req_msg_0 <= 2'b00;
      PI_f_req_valid_0 <= 1'b0;
      PI_f_owner_valid <= 1'b1;
      PI_f_sharers <= 2'b00;
      PI_f_req_msg_1 <= 2'b00;
      PI_f_req_valid_1 <= 1'b0;
      PI_i_rst_n <= 1'b1;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
