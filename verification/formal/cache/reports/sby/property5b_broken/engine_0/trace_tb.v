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
  reg [0:0] PI_f_req_valid;
  reg [3:0] PI_f_line_state;
  reg [0:0] PI_i_clk;
  reg [0:0] PI_f_req_write;
  reg [0:0] PI_i_rst_n;
  cache_writable_state UUT (
    .f_req_valid(PI_f_req_valid),
    .f_line_state(PI_f_line_state),
    .i_clk(PI_i_clk),
    .f_req_write(PI_f_req_write),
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
    // UUT.$auto$async2sync.\cc:107:execute$11  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$15  = 1'b1;

    // state 0
    PI_f_req_valid = 1'b1;
    PI_f_line_state = 4'b0010;
    PI_i_clk = 1'b0;
    PI_f_req_write = 1'b1;
    PI_i_rst_n = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_f_req_valid <= 1'b0;
      PI_f_line_state <= 4'b0011;
      PI_i_clk <= 1'b0;
      PI_f_req_write <= 1'b0;
      PI_i_rst_n <= 1'b1;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
