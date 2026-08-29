import uvm_pkg::*;
`include "uvm_macros.svh"

class cache_env extends uvm_env;
    `uvm_component_utils(cache_env)
    cache_agent agent;
    cache_scb scb;
    cache_cov cov;

    function new(string name = "cache_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = cache_agent::type_id::create("agent", this);
        scb   = cache_scb::type_id::create("scb", this);
        cov   = cache_cov::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.response_ap.connect(scb.response_export);
        agent.response_ap.connect(cov.response_export);
        agent.request_ap.connect(cov.analysis_export);
    endfunction
endclass: cache_env
