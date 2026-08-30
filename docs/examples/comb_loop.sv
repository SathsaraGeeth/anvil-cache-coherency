module comb_loop;
    logic loop_signal;

    always_comb begin
        loop_signal = ~loop_signal;
    end

    initial begin
        #1;
        $display("loop_signal = %b", loop_signal);
        $finish;
    end
endmodule
