import uvm_pkg::*;
`include "uvm_macros.svh"

import core_pkg::*;
import cache_pkg::*;
import interface_pkg::*;
import coherency_pkg::*;

class cache_drv extends uvm_driver #(cache_txn);

    `uvm_component_utils(cache_drv)

    virtual cache_subsystem_if vif;

    mailbox #(cache_txn) req_q [NUM_CACHES];

    cache_txn pending [longint unsigned];
    longint unsigned queued_count;
    longint unsigned completed_count;

    uvm_analysis_port #(cache_txn) request_ap;
    uvm_analysis_port #(cache_txn) response_ap;


    function new(
        string name = "cache_drv",
        uvm_component parent = null
    );
        super.new(name, parent);

        request_ap  = new("request_ap", this);
        response_ap = new("response_ap", this);

        for (int i = 0; i < NUM_CACHES; i++)
            req_q[i] = new();
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual cache_subsystem_if)::get(this, "", "vif", vif))
            `uvm_fatal("CACHE_DRV", "virtual interface not set")
    endfunction


    /*
     * Concurrent drivers per cache
     */
    task run_phase(uvm_phase phase);
        reset_signals();
        wait (vif.rst_n);

        fork
            dispatch_requests();
            collect_responses();

            for (int i = 0; i < NUM_CACHES; i++) begin
                automatic int cache_id = i;
                fork
                    drive_cache(cache_id);
                join_none
            end
        join
    endtask


    task reset_signals();
        for (int i = 0; i < NUM_CACHES; i++) begin
            vif.cpu_req_valid[i] <= 1'b0;
            vif.cpu_rsp_ready[i] <= 1'b1;
        end
    endtask


    task dispatch_requests();
        cache_txn txn;
        cache_txn req;
        longint unsigned completed;

        forever begin
            seq_item_port.get_next_item(txn);

            req = cache_txn::type_id::create(
                $sformatf("req_cache%0d_id%0d", txn.cache_id, txn.id));

            req.copy(txn);
            completed = completed_count;
            req_q[txn.cache_id].put(req);
            queued_count++;
            wait (completed_count != completed);
            seq_item_port.item_done();

        end
    endtask


    task drive_cache(int unsigned cache_id);
        cache_txn txn;
        longint unsigned key;

        forever begin
            req_q[cache_id].get(txn);
            drive_request(txn);

            do @(posedge vif.clk);
            while (!vif.cpu_req_ready[cache_id]);

            key = transaction_key(txn.cache_id, txn.id);

            if (pending.exists(key))
                `uvm_fatal("CACHE_DRV",
                            $sformatf("duplicate outstanding transaction cache%0d id=%0d",
                                    txn.cache_id, txn.id)
                        )

            pending[key] = txn;

            `uvm_info("CACHE_DRV",
                        $sformatf(
                            "request cache%0d id=%0d addr=%h op=%s",
                            txn.cache_id,
                            txn.id,
                            txn.addr,
                            txn.op.name()),
                            UVM_HIGH
                    )

            request_ap.write(txn);
            vif.cpu_req_valid[cache_id] <= 1'b0;

        end
    endtask


    task drive_request(cache_txn txn);

        vif.cpu_req[txn.cache_id].addr         <= txn.addr;
        vif.cpu_req[txn.cache_id].id           <= txn.id;
        vif.cpu_req[txn.cache_id].op           <= txn.op;
        vif.cpu_req[txn.cache_id].mem_type     <= txn.mem_type;
        vif.cpu_req[txn.cache_id].size         <= txn.size;
        vif.cpu_req[txn.cache_id].wdata        <= txn.wdata;
        vif.cpu_req[txn.cache_id].wstrb        <= txn.wstrb;
        vif.cpu_req[txn.cache_id].compare_data <= txn.compare_data;

        vif.cpu_req_valid[txn.cache_id] <= 1'b1;

    endtask


    /*
     * Collect CPU responses
     *
     * Matched against outstanding transactions using
     * cache ID and request ID
     */
    task collect_responses();
        cache_txn txn;
        longint unsigned key;

        forever begin
            @(posedge vif.clk);

            for (int i = 0; i < NUM_CACHES; i++) begin
                if (!(vif.cpu_rsp_valid[i] && vif.cpu_rsp_ready[i]))
                    continue;
                key = transaction_key(i, vif.cpu_rsp[i].id);

                if (!pending.exists(key))
                    `uvm_fatal("CACHE_DRV",
                                $sformatf(
                                    "unexpected response cache%0d id=%0d",
                                    i,
                                    vif.cpu_rsp[i].id)
                              )

                txn       = pending[key];
                txn.rdata = vif.cpu_rsp[i].rdata;
                txn.atomic_success = vif.cpu_rsp[i].atomic_success;

                `uvm_info("CACHE_DRV",
                            $sformatf(
                                "response cache%0d id=%0d data=%h",
                                txn.cache_id,
                                txn.id,
                                txn.rdata),
                            UVM_HIGH
                    )

                response_ap.write(txn);
                pending.delete(key);
                completed_count++;

            end
        end
    endtask


    function automatic longint unsigned transaction_key(
        int unsigned           cache_id,
        bit [CPU_REQ_ID_W-1:0] id);

        return (longint'(cache_id) << CPU_REQ_ID_W) | longint'(id);
    endfunction

endclass : cache_drv
