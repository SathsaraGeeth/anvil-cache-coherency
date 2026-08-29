import uvm_pkg::*;
`include "uvm_macros.svh"

class cache_seqr extends uvm_sequencer #(cache_txn);
    `uvm_component_utils(cache_seqr)

    function new(string name = "cache_seqr", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
endclass: cache_seqr
