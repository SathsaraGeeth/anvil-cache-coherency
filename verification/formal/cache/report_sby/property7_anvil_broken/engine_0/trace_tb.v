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
  reg [0:0] PI_f_req0_valid;
  reg [0:0] PI_i_clk;
  reg [0:0] PI_f_req1_store;
  reg [0:0] PI_i_rst_n;
  reg [63:0] PI_f_req1_data;
  reg [0:0] PI_f_req1_valid;
  reg [63:0] PI_f_req0_data;
  reg [0:0] PI_f_req0_store;
  latest_write_anvil UUT (
    .f_req0_valid(PI_f_req0_valid),
    .i_clk(PI_i_clk),
    .f_req1_store(PI_f_req1_store),
    .i_rst_n(PI_i_rst_n),
    .f_req1_data(PI_f_req1_data),
    .f_req1_valid(PI_f_req1_valid),
    .f_req0_data(PI_f_req0_data),
    .f_req0_store(PI_f_req0_store)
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
    // UUT.$auto$async2sync.\cc:107:execute$99  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$103  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$97  = 1'b1;
    // UUT.$auto$async2sync.\cc:221:execute$50  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$54  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$58  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$62  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$66  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$74  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$78  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$82  = 1'b0;
    // UUT.$auto$async2sync.\cc:221:execute$86  = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    // UUT.$auto$async2sync.\cc:221:execute$90  = 129'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
    UUT.f_bad_read_seen = 1'b0;
    UUT.r_formal_reset = 2'b00;
    UUT.r_store_accepted = 1'b0;

    // state 0
    PI_f_req0_valid = 1'b0;
    PI_i_clk = 1'b0;
    PI_f_req1_store = 1'b0;
    PI_i_rst_n = 1'b0;
    PI_f_req1_data = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    PI_f_req1_valid = 1'b0;
    PI_f_req0_data = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    PI_f_req0_store = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_f_req0_valid <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_req1_store <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_req1_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req1_valid <= 1'b0;
      PI_f_req0_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req0_store <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_f_req0_valid <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_req1_store <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_req1_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req1_valid <= 1'b0;
      PI_f_req0_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req0_store <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_f_req0_valid <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_req1_store <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_req1_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req1_valid <= 1'b0;
      PI_f_req0_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req0_store <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_f_req0_valid <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_req1_store <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_req1_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req1_valid <= 1'b0;
      PI_f_req0_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req0_store <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_f_req0_valid <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_req1_store <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_req1_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req1_valid <= 1'b0;
      PI_f_req0_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req0_store <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_f_req0_valid <= 1'b0;
      PI_i_clk <= 1'b0;
      PI_f_req1_store <= 1'b0;
      PI_i_rst_n <= 1'b0;
      PI_f_req1_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req1_valid <= 1'b0;
      PI_f_req0_data <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_f_req0_store <= 1'b0;
    end

    genclock <= cycle < 6;
    cycle <= cycle + 1;
  end
endmodule
