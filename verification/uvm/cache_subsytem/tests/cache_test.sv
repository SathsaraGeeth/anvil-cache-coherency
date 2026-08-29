import uvm_pkg::*;
`include "uvm_macros.svh"

class cache_test extends uvm_test;
    `uvm_component_utils(cache_test)

    cache_env env;
    cache_seq seq;

    function new(string name = "cache_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = cache_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        seq = cache_seq::type_id::create("seq");
        fork
            begin
                seq.start(env.agent.seqr);
                wait (env.agent.drv.completed_count == env.agent.drv.queued_count);
            end
            begin
                repeat (10000000) @(posedge env.agent.drv.vif.clk);
                `uvm_error("TEST_TIMEOUT", $sformatf("timeout: queued=%0d completed=%0d", env.agent.drv.queued_count, env.agent.drv.completed_count))
            end
        join_any
        disable fork;
        phase.drop_objection(this);
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server rs;
        int errors;
        int fatals;
        int fd;
        string result;
        string report;

        rs     = uvm_report_server::get_server();
        errors = rs.get_severity_count(UVM_ERROR);
        fatals = rs.get_severity_count(UVM_FATAL);
        result = ((errors == 0) && (fatals == 0)) ? "PASS" : "FAIL";

        report = $sformatf("UVM TEST REPORT\n================\nTest          : %s\nSequence      : cache_seq\nResult        : %s\nUVM errors    : %0d\nUVM fatals    : %0d\nGenerated     : %0d\nAccepted      : %0d\nResponses     : %0d\nRejected      : %0d\nRequest cov   : %0.2f%%\nResponse cov  : %0.2f%%\n\n",
            get_name(), result, errors, fatals,
            env.agent.drv.queued_count,
            env.cov.issue_count,
            env.cov.issue_count - env.cov.pending.num(),
            env.scb.rejected_count,
            env.cov.cache_cg.get_coverage(),
            env.cov.response_cg.get_coverage()
        );

        `uvm_info("TEST_REPORT", report, UVM_NONE)

        fd = $fopen("uvm_test_report.txt", "w");
        if (fd != 0) begin
            $fwrite(fd, "%s", report);
            $fclose(fd);
        end
    endfunction

endclass: cache_test
