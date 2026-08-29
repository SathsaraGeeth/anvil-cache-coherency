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
  reg [0:0] PI_f_rsp_valid;
  reg [0:0] PI_f_snp_ready;
  reg [0:0] PI_f_snp_valid;
  reg [0:0] PI_f_rsp_ready;
  reg [75:0] PI_f_snp;
  reg [76:0] PI_f_rsp;
  directory_stability UUT (
    .i_clk(PI_i_clk),
    .i_rst_n(PI_i_rst_n),
    .f_rsp_valid(PI_f_rsp_valid),
    .f_snp_ready(PI_f_snp_ready),
    .f_snp_valid(PI_f_snp_valid),
    .f_rsp_ready(PI_f_rsp_ready),
    .f_snp(PI_f_snp),
    .f_rsp(PI_f_rsp)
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
    // UUT.$auto$async2sync.\cc:107:execute$18  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$22  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$28  = 1'b1;

    // state 0
    PI_i_clk = 1'b0;
    PI_i_rst_n = 1'b1;
    PI_f_rsp_valid = 1'b1;
    PI_f_snp_ready = 1'b0;
    PI_f_snp_valid = 1'b1;
    PI_f_rsp_ready = 1'b0;
    PI_f_snp = 76'b0000000000000000000000000000000000000000000000000000000000000000000000000000;
    PI_f_rsp = 77'b00000000000000000000000000000000000000000000000000000000000000000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_i_clk <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_rsp_valid <= 1'b0;
      PI_f_snp_ready <= 1'b0;
      PI_f_snp_valid <= 1'b0;
      PI_f_rsp_ready <= 1'b0;
      PI_f_snp <= 76'b0000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_f_rsp <= 77'b00000000000000000000000000000000000000000000000000000000000000000000000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
