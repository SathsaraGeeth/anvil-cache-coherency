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

    property signal_converges;
        always $stable(loop_signal);
    endproperty: signal_converges

    signal_converges_assert:
        assert property (signal_converges)
            else $info("signal_converges failed");
endmodule
