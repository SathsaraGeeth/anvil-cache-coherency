import uvm_pkg::*;
`include "uvm_macros.svh"

class cache_agent extends uvm_agent;

    `uvm_component_utils(cache_agent)

    cache_seqr seqr;
    cache_drv  drv;
    cache_mon  mon;

    uvm_analysis_port #(cache_txn) request_ap;
    uvm_analysis_port #(cache_txn) response_ap;

    function new(string name = "cache_agent", uvm_component parent = null);
        super.new(name, parent);
        request_ap  = new("request_ap", this);
        response_ap = new("response_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        seqr = cache_seqr::type_id::create("seqr", this);
        drv  = cache_drv ::type_id::create("drv",  this);
        mon  = cache_mon ::type_id::create("mon",  this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(seqr.seq_item_export);
        mon.request_ap.connect(request_ap);
        mon.response_ap.connect(response_ap);
    endfunction

endclass : cache_agent
