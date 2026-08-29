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
  reg [0:0] PI_f_line_valid;
  reg [3:0] PI_f_upstream_trans_id;
  reg [63:0] PI_f_upstream_addr;
  reg [0:0] PI_f_upstream_valid;
  reg [0:0] PI_i_rst_n;
  reg [0:0] PI_i_clk;
  reg [0:0] PI_f_upstream_requester;
  reg [0:0] PI_f_stage_ready;
  cache_transient_state UUT (
    .f_line_valid(PI_f_line_valid),
    .f_upstream_trans_id(PI_f_upstream_trans_id),
    .f_upstream_addr(PI_f_upstream_addr),
    .f_upstream_valid(PI_f_upstream_valid),
    .i_rst_n(PI_i_rst_n),
    .i_clk(PI_i_clk),
    .f_upstream_requester(PI_f_upstream_requester),
    .f_stage_ready(PI_f_stage_ready)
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
    // UUT.$auto$async2sync.\cc:107:execute$60  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$64  = 1'b1;
    UUT._witness_.anyinit_past_32 = 1'b0;
    UUT._witness_.anyinit_past_37 = 1'b0;
    UUT._witness_.anyinit_past_41 = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT._witness_.anyinit_past_45 = 1'b0;
    UUT._witness_.anyinit_past_49 = 4'b0000;
    UUT.f_stage_addr = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.f_stage_requester = 1'b0;
    UUT.f_stage_trans_id = 4'b0000;
    UUT.f_stage_valid = 1'b0;
    UUT.symbiyosys_past_valid = 1'b0;

    // state 0
    PI_f_line_valid = 1'b0;
    PI_f_upstream_trans_id = 4'b0000;
    PI_f_upstream_addr = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    PI_f_upstream_valid = 1'b0;
    PI_i_rst_n = 1'b0;
    PI_i_clk = 1'b0;
    PI_f_upstream_requester = 1'b0;
    PI_f_stage_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_f_line_valid <= 1'b0;
      PI_f_upstream_trans_id <= 4'b1110;
      PI_f_upstream_addr <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_upstream_valid <= 1'b1;
      PI_i_rst_n <= 1'b1;
      PI_i_clk <= 1'b0;
      PI_f_upstream_requester <= 1'b0;
      PI_f_stage_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_f_line_valid <= 1'b0;
      PI_f_upstream_trans_id <= 4'b0000;
      PI_f_upstream_addr <= 64'b1111111111111111111111111111111111111111111111111111111111111111;
      PI_f_upstream_valid <= 1'b1;
      PI_i_rst_n <= 1'b1;
      PI_i_clk <= 1'b0;
      PI_f_upstream_requester <= 1'b1;
      PI_f_stage_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_f_line_valid <= 1'b0;
      PI_f_upstream_trans_id <= 4'b0000;
      PI_f_upstream_addr <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_upstream_valid <= 1'b0;
      PI_i_rst_n <= 1'b1;
      PI_i_clk <= 1'b0;
      PI_f_upstream_requester <= 1'b0;
      PI_f_stage_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_f_line_valid <= 1'b0;
      PI_f_upstream_trans_id <= 4'b0000;
      PI_f_upstream_addr <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_upstream_valid <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_upstream_requester <= 1'b0;
      PI_f_stage_ready <= 1'b0;
    end

    genclock <= cycle < 4;
    cycle <= cycle + 1;
  end
endmodule
