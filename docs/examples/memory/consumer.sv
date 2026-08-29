module consumer;

logic       w_clk;
logic       w_rst_n;
logic       w_req_valid;
logic       w_req_ready;
logic [7:0] w_req_addr;
logic       w_resp_ready;
logic       w_resp_valid;
logic [7:0] w_resp_data;

`ifdef USE_MEM_HAZ
mem_haz mem_u (
`else
mem mem_u (
`endif
    .i_clk        (w_clk),
    .i_rst_n      (w_rst_n),
    .i_req_valid  (w_req_valid),
    .o_req_ready  (w_req_ready),
    .i_req_addr   (w_req_addr),
    .i_resp_ready (w_resp_ready),
    .o_resp_valid (w_resp_valid),
    .o_resp_data  (w_resp_data)
);

always #5 w_clk = ~w_clk;

initial begin
    w_clk   = 0;
    w_rst_n = 0;

    w_req_valid  = 0;
    w_req_addr   = 0;
    w_resp_ready = 1;

    #20;
    w_rst_n = 1;

    wait (w_req_ready);
    w_req_addr  <= 8'h10;
    w_req_valid <= 1;
    @(posedge w_clk);
    @(negedge w_clk);

    // queue the next request while waiting for the first response
    w_req_addr <= 8'h20;
    wait (w_resp_valid);
    wait (w_req_ready);
    @(posedge w_clk);
    @(negedge w_clk);

    w_req_addr <= 8'h30;
    wait (w_resp_valid);
    wait (w_req_ready);
    @(posedge w_clk);
    @(negedge w_clk);

    w_req_addr <= 8'h40;
    wait (w_resp_valid);
    wait (w_req_ready);
    @(posedge w_clk);
    @(negedge w_clk);

    w_req_addr <= 8'h50;
    wait (w_resp_valid);
    wait (w_req_ready);
    @(posedge w_clk);
    @(negedge w_clk);
    w_req_valid <= 0;
    wait (w_resp_valid);

    #20;
    $finish;
end

always_ff @(posedge w_clk) begin
    if (w_resp_valid)
        $display("data=%h time=%0t", w_resp_data, $time);
end

endmodule: consumer
