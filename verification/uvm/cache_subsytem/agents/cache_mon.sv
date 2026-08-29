import uvm_pkg::*;
`include "uvm_macros.svh"

import core_pkg::*;
import cache_pkg::*;
import interface_pkg::*;
import coherency_pkg::*;

class cache_mon extends uvm_monitor;

    `uvm_component_utils(cache_mon)

    virtual cache_subsystem_if vif;

    uvm_analysis_port #(cache_txn) request_ap;
    uvm_analysis_port #(cache_txn) response_ap;

    cache_txn pending [longint unsigned];


    function new(string name = "cache_mon",
                 uvm_component parent = null);

        super.new(name, parent);

        request_ap  = new("request_ap", this);
        response_ap = new("response_ap", this);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual cache_subsystem_if)::get(this, "", "vif", vif))
            `uvm_fatal("CACHE_MON", "virtual interface not set")
    endfunction


    task run_phase(uvm_phase phase);
        wait (vif.rst_n);

        forever begin
            @(posedge vif.clk);
            for (int i = 0; i < NUM_CACHES; i++) begin

                if (vif.cpu_req_valid[i] && vif.cpu_req_ready[i])
                    sample_request(i);

                if (vif.cpu_rsp_valid[i] && vif.cpu_rsp_ready[i])
                    sample_response(i);

            end
        end
    endtask


    task sample_request(int unsigned cache_id);
        cache_txn txn;
        cache_txn observed;
        longint unsigned key;

        txn = cache_txn::type_id::create($sformatf("request_cache%0d_id%0d",
                                          cache_id, vif.cpu_req[cache_id].id));

        txn.cache_id     = cache_id;
        txn.addr         = vif.cpu_req[cache_id].addr;
        txn.id           = vif.cpu_req[cache_id].id;
        txn.op           = vif.cpu_req[cache_id].op;
        txn.mem_type     = vif.cpu_req[cache_id].mem_type;
        txn.size         = vif.cpu_req[cache_id].size;
        txn.wdata        = vif.cpu_req[cache_id].wdata;
        txn.wstrb        = vif.cpu_req[cache_id].wstrb;
        txn.compare_data = vif.cpu_req[cache_id].compare_data;

        key = transaction_key(cache_id, txn.id);

        if (pending.exists(key))
            `uvm_error("CACHE_MON",
                        $sformatf(
                            "duplicate outstanding request cache%0d id=%0d",
                            cache_id,
                            txn.id
                        )
                    )

        pending[key] = txn;

        /*
         * Publish a copy of the object so later response updates do not
         * modify a transaction already consumed subcribers
         */
        $cast(observed, txn.clone());

        request_ap.write(observed);

    endtask


    task sample_response(int unsigned cache_id);
        cache_txn txn;
        longint unsigned key;

        key = transaction_key(
            cache_id,
            vif.cpu_rsp[cache_id].id
        );

        if (!pending.exists(key)) begin

            `uvm_error("CACHE_MON",
                        $sformatf(
                            "unexpected response cache%0d id=%0d",
                            cache_id,
                            vif.cpu_rsp[cache_id].id
                        )
                    )

            return;

        end

        txn       = pending[key];
        txn.rdata = vif.cpu_rsp[cache_id].rdata;
        txn.atomic_success = vif.cpu_rsp[cache_id].atomic_success;
        response_ap.write(txn);
        pending.delete(key);

    endtask


    function automatic longint unsigned transaction_key(
        int unsigned           cache_id,
        bit [CPU_REQ_ID_W-1:0] id);

        return (longint'(cache_id) << CPU_REQ_ID_W) | longint'(id);
    endfunction
    
endclass : cache_mon
