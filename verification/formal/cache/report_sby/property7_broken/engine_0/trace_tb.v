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
  reg [0:0] PI_i_rst_n;
  reg [63:0] PI_f_write_data;
  reg [0:0] PI_f_read_complete;
  reg [0:0] PI_f_write_commit;
  cache_latest_write UUT (
    .i_clk(PI_i_clk),
    .i_rst_n(PI_i_rst_n),
    .f_write_data(PI_f_write_data),
    .f_read_complete(PI_f_read_complete),
    .f_write_commit(PI_f_write_commit)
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
    // UUT.$auto$async2sync.\cc:107:execute$40  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$44  = 1'b1;
    UUT.f_latest_write = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.f_latest_write_valid = 1'b1;

    // state 0
    PI_i_clk = 1'b0;
    PI_i_rst_n = 1'b1;
    PI_f_write_data = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    PI_f_read_complete = 1'b1;
    PI_f_write_commit = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_i_clk <= 1'b0;
      PI_i_rst_n <= 1'b1;
      PI_f_write_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_read_complete <= 1'b1;
      PI_f_write_commit <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
