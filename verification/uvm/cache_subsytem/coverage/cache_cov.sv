import uvm_pkg::*;
`include "uvm_macros.svh"

import core_pkg::*;
import cache_pkg::*;
import coherency_pkg::*;

`uvm_analysis_imp_decl(_rsp)

class cache_cov extends uvm_subscriber #(cache_txn);
    `uvm_component_utils(cache_cov)

    typedef struct {
        longint unsigned issue_cycle;
        longint unsigned issue_order;
    } pending_info_t;

    typedef bit [CACHE_ID_W + CPU_REQ_ID_W - 1:0] txn_key_t;
    virtual cache_subsystem_if                    vif;
    uvm_analysis_imp_rsp #(cache_txn, cache_cov)  response_export;

    cache_txn        sampled;
    pending_info_t   pending [txn_key_t];
    longint unsigned cycle;
    longint unsigned issue_count;
    int unsigned     sampled_latency;
    bit              sampled_reordered;

    covergroup cache_cg;
        option.per_instance = 1;

        /*
         * Requesting cache
         *
         * Makes sure traffic is from every client
         * Targets bugs where one client path behaves differently
         */
        cp_cache: coverpoint sampled.cache_id {
            bins cache[] = {[0:NUM_CACHES-1]};
        }

        /*
         * Operation type
         *
         * Tracks the actual CPU memory operations
         * Targets bugs specific to load, store, LR/SC and individual atomic paths
         */
        cp_op: coverpoint sampled.op {
            bins load           = {CPU_LOAD};
            bins store          = {CPU_STORE};
            bins lr             = {CPU_LR};
            bins sc             = {CPU_SC};
            bins read_exclusive = {CPU_READ_EXCLUSIVE};
            bins amo_xchg       = {CPU_AMO_XCHG};
            bins amo_add        = {CPU_AMO_ADD};
            bins amo_sub        = {CPU_AMO_SUB};
            bins amo_and        = {CPU_AMO_AND};
            bins amo_or         = {CPU_AMO_OR};
            bins amo_xor        = {CPU_AMO_XOR};
            bins amo_not        = {CPU_AMO_NOT};
            bins amo_neg        = {CPU_AMO_NEG};
            bins amo_cmpxchg    = {CPU_AMO_CMPXCHG};
        }

        /*
         * Operation class
         *
         * Targets bugs where read, write and exclusive requests take the wrong protocol path
         */
        cp_write: coverpoint cpu_op_is_write(sampled.op) {
            bins read  = {0};
            bins write = {1};
        }

        cp_exclusive: coverpoint cpu_op_is_exclusive(sampled.op) {
            bins normal    = {0};
            bins exclusive = {1};
        }

        cp_atomic: coverpoint cpu_op_is_atomic(sampled.op) {
            bins normal = {0};
            bins atomic = {1};
        }

        /*
         * Memory type
         *
         * Covers cacheable and uncacheable request
         * Targets bugs where MEM_UC requests accidentally enter the cacheable pipeline
         * and vise versa
         */
        cp_mem_type: coverpoint sampled.mem_type {
            bins write_back  = {MEM_WB};
            bins uncacheable = {MEM_UC};
        }

        /*
         * Access size
         *
         * Covers byte through XLEN-sized accesses
         * Targets bugs in byte selection, alignment and partial write handling
         */
        cp_size: coverpoint sampled.size {
            bins byte_access  = {0};
            bins half_access  = {1};
            bins word_access  = {2};
            bins dword_access = {3};
        }

        /*
         * Cache line offset
         *
         * Covers accesses within a cache line
         * Targets bugs around line boundaries and incorrect byte/word selection
         */
        cp_line_offset: coverpoint sampled.addr[BYTE_OFFSET_W-1:0] {
            bins first_word = {'h00};
            bins middle[]   = {['h08:'h30]};
            bins last_word  = {'h38};
        }

        /*
         * 8B alignment
         *
         * Separates naturally aligned accesses from misaligned accesses
         * Targets bugs in misaligned and bus-lock fallback paths
         */
        cp_alignment: coverpoint sampled.addr[2:0] {
            bins aligned    = {3'b000};
            bins misaligned = {[3'b001:3'b111]};
        }

        /*
         * Cache line crossing
         *
         * Detects 8B accesses which start too close to the end of a line
         * Targets bugs where one operation incorrectly updates or loses data across two lines
         */
        cp_cross_line: coverpoint ((sampled.addr[BYTE_OFFSET_W-1:0] + (1 << sampled.size)) > (1 << BYTE_OFFSET_W)) {
            bins contained  = {0};
            bins cross_line = {1};
        }

        /*
         * Write strobe
         *
         * Separates no write, full write and partial write cases
         * Targets bugs where byte enables update the wrong bytes
         */
        cp_strobe: coverpoint sampled.wstrb {
            bins none = {'0};
            bins full = {'1};
            bins single_byte[] = {
                8'b0000_0001,
                8'b0000_0010,
                8'b0000_0100,
                8'b0000_1000,
                8'b0001_0000,
                8'b0010_0000,
                8'b0100_0000,
                8'b1000_0000
            };
            bins partial = default;
        }

        /*
         * Cache x operation
         *
         * Makes sure important operations are from every cache
         * Targets bugs that only appear on one requester or client interface
         */
        cache_x_op:
            cross cp_cache, cp_op;

        /*
         * Cache x exclusive
         *
         * Makes sure every cache requests both normal and exclusive accesses
         * Targets asymmetric ownership and invalidation handling
         */
        cache_x_exclusive:
            cross cp_cache, cp_exclusive;

        /*
         * Atomic x cache
         *
         * Makes sure atomic paths are exercised from every cache
         * Targets bugs where atomic handling depends incorrectly on requester identity
         */
        cache_x_atomic:
            cross cp_cache, cp_atomic;

        /*
         * Operation x memory type
         *
         * Covers cacheable and uncacheable versions of operations
         * Targets bugs in routing between cache and bus-lock paths
         */
        op_x_mem_type:
            cross cp_op, cp_mem_type;

        /*
         * Atomic x alignment
         *
         * Separates naturally aligned atomics from misaligned atomics
         * Targets bugs in the normal atomic path and misaligned fallback path
         */
        atomic_x_alignment:
            cross cp_atomic, cp_alignment;

        /*
         * Atomic x line crossing
         *
         * Explicitly covers atomics which cross cache line boundaries
         * Targets the previous corruption class involving cross line atomic operations
         */
        atomic_x_cross_line:
            cross cp_atomic, cp_cross_line;

        /*
         * Write x strobe
         *
         * Checks byte enable behavior across read and write operations
         * Targets bugs where write masks are ignored or incorrectly applied
         */
        write_x_strobe:
            cross cp_write, cp_strobe;

        /*
         * Cache x memory type
         *
         * Makes sure every client exercises cacheable and uncacheable paths
         * Targets bugs where one cache routes MEM_UC traffic incorrectly
         */
        cache_x_mem_type:
            cross cp_cache, cp_mem_type;
    endgroup

    covergroup response_cg;
        option.per_instance = 1;

        /*
         * Response operation
         *
         * Makes sure every request type reaches completion
         * Targets bugs where accepted operations are lost or never produce a response
         */
        cp_rsp_op: coverpoint sampled.op {
            bins load           = {CPU_LOAD};
            bins store          = {CPU_STORE};
            bins lr             = {CPU_LR};
            bins sc             = {CPU_SC};
            bins read_exclusive = {CPU_READ_EXCLUSIVE};
            bins amo_xchg       = {CPU_AMO_XCHG};
            bins amo_add        = {CPU_AMO_ADD};
            bins amo_sub        = {CPU_AMO_SUB};
            bins amo_and        = {CPU_AMO_AND};
            bins amo_or         = {CPU_AMO_OR};
            bins amo_xor        = {CPU_AMO_XOR};
            bins amo_not        = {CPU_AMO_NOT};
            bins amo_neg        = {CPU_AMO_NEG};
            bins amo_cmpxchg    = {CPU_AMO_CMPXCHG};
        }

        /*
         * Response cache
         *
         * Makes sure every cache receives completed responses
         * Targets bugs where responses are returned to the wrong requester
         */
        cp_rsp_cache: coverpoint sampled.cache_id {
            bins cache[] = {[0:NUM_CACHES-1]};
        }

        /*
         * LR / SC result
         *
         * Covers both successful and failed store conditional operations
         * Targets bugs where reservations are incorrectly kept or invalidated
         */
        cp_sc_result: coverpoint sampled.rdata iff (sampled.op == CPU_SC) {
            bins success = {0};
            bins failure = default;
        }

        /*
         * AMO result
         *
         * Covers returned values from atomic operations
         * Targets bugs where atomics complete but return stale or incorrect data
         */
        cp_amo_result: coverpoint sampled.rdata iff (cpu_op_is_atomic(sampled.op)) {
            bins zero    = {0};
            bins nonzero = default;
        }

        /*
         * Response latency
         *
         * Covers cycles from request acceptance to response completion
         * Targets bugs where requests stall or remain in transient states too long
         */
        cp_latency: coverpoint sampled_latency {
            bins short     = {[1:5]};
            bins mid_range = {[6:20]};
            bins long      = {[21:100]};
            bins long_long = {[101:$]};
        }

        /*
         * Response ordering
         *
         * Covers inorder and reordered request completion
         * Targets bugs where overlapping responses are matched to the wrong request
         */
        cp_reordered: coverpoint sampled_reordered {
            bins in_order  = {0};
            /* 
             * IMPOSSIBLE: the driver serializes sequence items until response
             * TODO: upgrade the agent to support out of order
             */
            // bins reordered = {1};
        }

        /*
         * Operation x latency
         *
         * Covers latency behavior across operation types
         * Targets stalls specific to atomic, exclusive or ordinary requests
         */
        op_x_latency:
            cross cp_rsp_op, cp_latency;

        /*
         * Cache x latency
         *
         * Covers latency behavior independently for each cache
         * Targets asymmetric stalls between coherence clients
         */
        cache_x_latency:
            cross cp_rsp_cache, cp_latency;

        /*
         * Operation x ordering
         *
         * Covers reordered completion across operation types
         * Targets response matching bugs under overlapping traffic
         */
        /* 
         * IMPOSSIBLE: the driver serializes sequence items until response
         * TODO: upgrade the agent to support out of order
         */
        // op_x_reordered: cross cp_rsp_op, cp_reordered;
    endgroup

    function new(
        string name = "cache_cov",
        uvm_component parent = null
    );
        super.new(name, parent);

        response_export = new("response_export", this);

        cache_cg    = new();
        response_cg = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual cache_subsystem_if)::get(
            this, "", "vif", vif
        ))
            `uvm_fatal("CACHE_COV", "virtual interface not set")
    endfunction

    /*
     * Transaction key
     *
     * Cache ID and request ID uniquely identify an outstanding transaction
     * Targets bugs where equal request IDs from different caches are confused
     */
    function automatic txn_key_t transaction_key(
        bit [CACHE_ID_W-1:0]   cache_id,
        bit [CPU_REQ_ID_W-1:0] id
    );
        return {cache_id, id};
    endfunction

    /*
     * Request coverage
     *
     * Samples request properties and records request timing and ordering
     * Targets request combinations and provides state for response coverage
     */
    function void write(cache_txn txn);
        txn_key_t key;

        sampled = txn;
        cache_cg.sample();

        key = transaction_key(txn.cache_id, txn.id);

        if (pending.exists(key)) begin
            `uvm_error(
                "CACHE_COV",
                $sformatf(
                    "duplicate outstanding request cache%0d id=%0d",
                    txn.cache_id,
                    txn.id
                )
            )
            return;
        end

        pending[key].issue_cycle = cycle;
        pending[key].issue_order = issue_count;

        issue_count++;
    endfunction

    /*
     * Response coverage
     *
     * Matches the response with its request and samples result, latency and ordering
     * Targets lost, delayed and incorrectly matched responses
     */
    function void write_rsp(cache_txn txn);
        txn_key_t key;
        longint unsigned order;

        key = transaction_key(txn.cache_id, txn.id);

        if (!pending.exists(key)) begin
            `uvm_error(
                "CACHE_COV",
                $sformatf(
                    "response without matching request cache%0d id=%0d",
                    txn.cache_id,
                    txn.id
                )
            )
            return;
        end

        sampled = txn;

        sampled_latency = cycle - pending[key].issue_cycle;
        order = pending[key].issue_order;

        sampled_reordered = 1'b0;

        foreach (pending[k]) begin
            if ((k != key) &&
                (pending[k].issue_order < order)) begin
                sampled_reordered = 1'b1;
                break;
            end
        end

        response_cg.sample();

        pending.delete(key);
    endfunction

    /*
     * Coverage clock
     *
     * Counts DUT clock cycles for request to response latency
     * Targets timing dependent stalls without probing DUT internal state
     */
    task run_phase(uvm_phase phase);
        cycle       = 0;
        issue_count = 0;

        forever begin
            @(posedge vif.clk);
            cycle++;
        end
    endtask

endclass : cache_cov
