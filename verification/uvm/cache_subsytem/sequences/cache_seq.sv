import uvm_pkg::*;
`include "uvm_macros.svh"

import core_pkg::*;
import cache_pkg::*;
import coherency_pkg::*;

class cache_seq extends uvm_sequence #(cache_txn);

    `uvm_object_utils(cache_seq)

    int unsigned next_id = 0;

    function new(string name = "cache_seq");
        super.new(name);
    endfunction


    /*
     * Helpers
     */
    virtual task send_random(string name = "random_txn");
        cache_txn txn;

        txn = cache_txn::type_id::create(name);
        start_item(txn);

        if (!txn.randomize())
            `uvm_fatal("CACHE_SEQ",
                       $sformatf("Randomization failed: %s", name))

        txn.id = next_id[CPU_REQ_ID_W-1:0];
        next_id++;

        finish_item(txn);
    endtask


    virtual task send_txn(
        string               name,
        int unsigned         cache_id,
        bit [PHY_ADDR_W-1:0] addr,
        cpu_mem_op_e         op
    );
        cache_txn txn;

        txn = cache_txn::type_id::create(name);
        start_item(txn);

        if (!txn.randomize() with {
            txn.cache_id == local::cache_id;
            txn.addr     == local::addr;
            txn.op       == local::op;
        })
            `uvm_fatal("CACHE_SEQ",
                       $sformatf("Randomization failed: %s", name))

        txn.id = next_id[CPU_REQ_ID_W-1:0];
        next_id++;

        finish_item(txn);
    endtask


    virtual task send_uc_amo(
        string               name,
        int unsigned         cache_id,
        bit [PHY_ADDR_W-1:0] addr
    );
        cache_txn txn;

        txn = cache_txn::type_id::create(name);
        start_item(txn);

        if (!txn.randomize() with {
            txn.cache_id == local::cache_id;
            txn.addr     == local::addr;
            txn.op       == CPU_AMO_ADD;
            txn.mem_type == MEM_UC;
        })
            `uvm_fatal("CACHE_SEQ",
                       $sformatf("Randomization failed: %s", name))

        txn.id = next_id[CPU_REQ_ID_W-1:0];
        next_id++;

        finish_item(txn);
    endtask

    virtual task amo_operation_case();
        cpu_mem_op_e ops[$] = '{CPU_AMO_XCHG, CPU_AMO_SUB, CPU_AMO_AND,
                                CPU_AMO_OR, CPU_AMO_XOR, CPU_AMO_NOT,
                                CPU_AMO_NEG, CPU_AMO_CMPXCHG};
        foreach (ops[i])
            send_txn($sformatf("amo_op_%0d", i), i % NUM_CACHES,
                     'h440 + (i * 'h40), ops[i]);
    endtask

    virtual task read_exclusive_case();
        send_txn("read_exclusive", 0, 'h640, CPU_READ_EXCLUSIVE);
    endtask


    /*
     * Cold miss followed by cache hits
     *
     * First access fills the line and later accesses should hit
     * Targets bugs where fill state, valid bits, or hit detection are incorrect
     */
    virtual task cold_miss_hit_case();

        send_txn("cold_load",  0, 'h080, CPU_LOAD);
        send_txn("hit_store",  0, 'h080, CPU_STORE);
        send_txn("hit_reload", 0, 'h080, CPU_LOAD);

    endtask


    /*
     * Shared read case
     *
     * Both caches should be able to hold a clean shared copy
     * Targets bugs where sharer state or directory bits are updated incorrectly
     */
    virtual task shared_read_case();

        send_txn("shared_read_c0", 0, 'h100, CPU_LOAD);
        send_txn("shared_read_c1", 1, 'h100, CPU_LOAD);

    endtask


    /*
     * Shared -> Modified
     *
     * C0 reads A
     * C1 reads A
     * C0 writes A
     * Targets bugs where invalidation completes incorrectly before write ownership is granted
     */
    virtual task shared_to_modified_case();

        send_txn("shared_c0",  0, 'h140, CPU_LOAD);
        send_txn("shared_c1",  1, 'h140, CPU_LOAD);
        send_txn("upgrade_c0", 0, 'h140, CPU_STORE);

    endtask


    /*
     * Dirty owner -> remote reader
     *
     * Tests dirty data forwarding / writeback
     * Targets bugs where stale memory data is returned instead of the modified cache copy
     */
    virtual task dirty_to_reader_case();

        send_txn("dirty_owner",   0, 'h180, CPU_STORE);
        send_txn("remote_reader", 1, 'h180, CPU_LOAD);

    endtask


    /*
     * Dirty owner -> remote writer
     *
     * Ownership must migrate completely from C0 to C1
     * Targets bugs where old ownership or dirty state remains after the transfer
     */
    virtual task dirty_to_writer_case();

        send_txn("dirty_writer_c0", 0, 'h1c0, CPU_STORE);
        send_txn("dirty_writer_c1", 1, 'h1c0, CPU_STORE);

    endtask


    /*
     * Ownership ping pong
     *
     * Ownership must migrate back and forth
     * Targets bugs where repeated transitions leave stale owner or sharer state behind
     */
    virtual task ownership_ping_pong_case();

        send_txn("ping_c0_0", 0, 'h200, CPU_STORE);
        send_txn("ping_c1_0", 1, 'h200, CPU_STORE);
        send_txn("ping_c0_1", 0, 'h200, CPU_STORE);
        send_txn("ping_c1_1", 1, 'h200, CPU_STORE);

    endtask


    /*
     * False sharing
     *
     * Different words in the same cache line are written by different caches
     * Targets bugs where coherence is incorrectly tracked at word rather than line granularity
     */
    virtual task false_sharing_case();

        send_txn("false_share_c0_0", 0, 'h240, CPU_STORE);
        send_txn("false_share_c1_0", 1, 'h248, CPU_STORE);
        send_txn("false_share_c0_1", 0, 'h240, CPU_STORE);
        send_txn("false_share_c1_1", 1, 'h248, CPU_STORE);

        send_txn("false_share_read_0", 0, 'h240, CPU_LOAD);
        send_txn("false_share_read_1", 0, 'h248, CPU_LOAD);

    endtask


    /*
     * Atomic LR / SC success
     *
     * C0 reserves A
     * C0 SC must succeed
     * Targets bugs where reservations are cleared without an interfering access
     */
    virtual task lr_sc_success_case();

        send_txn("lr_success", 0, 'h280, CPU_LR);
        send_txn("sc_success", 0, 'h280, CPU_SC);

    endtask


    /*
     * Atomic LR / SC failure
     *
     * C0 reserves A
     * C1 modifies A
     * C0 SC must fail
     * Targets bugs where conflicting writes fail to invalidate the reservation
     */
    virtual task lr_sc_interference_case();

        send_txn("lr_interference",   0, 'h2c0, CPU_LR);
        send_txn("reservation_break", 1, 'h2c0, CPU_STORE);
        send_txn("sc_after_conflict", 0, 'h2c0, CPU_SC);

    endtask


    /*
     * Atomic hit
     *
     * Atomic executes while the line is already in M state
     * Targets bugs where unnecessary ownership requests or incorrect atomic data updates occur on hits
     */
    virtual task amo_modified_hit_case();

        send_txn("amo_m_seed", 0, 'h300, CPU_STORE);
        send_txn("amo_m_hit",  0, 'h300, CPU_AMO_ADD);
        send_txn("amo_m_read", 0, 'h300, CPU_LOAD);

    endtask


    /*
     * Atomic permission upgrade
     *
     * Line first becomes shared
     * C1 must upgrade S -> M before performing the atomic
     * Targets bugs where the atomic executes before all other shared copies are invalidated
     */
    virtual task amo_upgrade_case();

        send_txn("amo_upgrade_seed",  0, 'h340, CPU_STORE);
        send_txn("amo_upgrade_share", 1, 'h340, CPU_LOAD);
        send_txn("amo_upgrade_op",    1, 'h340, CPU_AMO_ADD);

        send_txn("amo_upgrade_read_c0", 0, 'h340, CPU_LOAD);
        send_txn("amo_upgrade_read_c1", 1, 'h340, CPU_LOAD);

    endtask


    /*
     * Atomic ownership transfer
     *
     * Atomic requester obtains data and ownership from the other cache
     * Targets bugs where data forwarding and ownership transfer are not serialized atomically
     */
    virtual task amo_ownership_transfer_case();

        send_txn("amo_owner_seed", 0, 'h380, CPU_STORE);
        send_txn("amo_remote",     1, 'h380, CPU_AMO_ADD);

        send_txn("amo_owner_read_c0", 0, 'h380, CPU_LOAD);
        send_txn("amo_owner_read_c1", 1, 'h380, CPU_LOAD);

    endtask


    /*
     * Uncacheable atomic
     *
     * Uncacheable atomics must use the bus lock path
     * Targets bugs where MEM_UC atomics accidentally enter the ordinary cacheable pipeline
     */
    virtual task uncacheable_atomic_case();

        send_uc_amo("uc_amo_c0", 0, 'h3c0);
        send_uc_amo("uc_amo_c1", 1, 'h3c0);

    endtask


    /*
     * Back to back ownership conflict
     *
     * Conflicting requests are issued with no unrelated traffic between them
     * Targets bugs in transient states when a new ownership request arrives immediately after another
     */
    virtual task back_to_back_conflict_case();

        send_txn("conflict_store_c0", 0, 'h0c0, CPU_STORE);
        send_txn("conflict_store_c1", 1, 'h0c0, CPU_STORE);
        send_txn("conflict_read_c0",  0, 'h0c0, CPU_LOAD);

    endtask


    /*
     * Set pressure and dirty eviction
     *
     * Five lines map to the same set in a 4-way cache
     * Targets bugs where dirty victims are replaced without being written back correctly
     */
    virtual task dirty_eviction_case();

        send_txn("evict_way_0", 0, 'h0000, CPU_STORE);
        send_txn("evict_way_1", 0, 'h1000, CPU_STORE);
        send_txn("evict_way_2", 0, 'h2000, CPU_STORE);
        send_txn("evict_way_3", 0, 'h3000, CPU_STORE);

        send_txn("evict_force", 0, 'h4000, CPU_STORE);
        send_txn("evict_reload", 0, 'h0000, CPU_LOAD);

    endtask


    /*
     * Dirty eviction followed by remote access
     *
     * Checks cache, directory and memory consistency after replacement
     * Targets bugs where the directory still believes an evicted cache owns the line
     */
    virtual task dirty_eviction_remote_case();

        send_txn("der_way_0", 0, 'h8000, CPU_STORE);
        send_txn("der_way_1", 0, 'h9000, CPU_STORE);
        send_txn("der_way_2", 0, 'ha000, CPU_STORE);
        send_txn("der_way_3", 0, 'hb000, CPU_STORE);

        send_txn("der_force_evict", 0, 'hc000, CPU_STORE);
        send_txn("der_remote_read", 1, 'h8000, CPU_LOAD);

    endtask


    /*
     * Misaligned cacheable atomic regression
     *
     * Misaligned 8B atomic crosses a cache line
     * It must use the bus lock path without corrupting either line
     */
    virtual task misaligned_atomic_regression_case();
        cache_txn txn;

        send_txn("misaligned_seed_lo", 0, 'h078, CPU_STORE);
        send_txn("misaligned_seed_hi", 0, 'h080, CPU_STORE);

        txn = cache_txn::type_id::create("misaligned_amo");

        txn.c_atomic.constraint_mode(0);

        start_item(txn);

        if (!txn.randomize() with {
            txn.cache_id == 1;
            txn.addr     == 'h07c;
            txn.op       == CPU_AMO_ADD;
            txn.mem_type == MEM_WB;
            txn.size     == 3;
            txn.wstrb    == '1;
        })
            `uvm_fatal("CACHE_SEQ",
                       "Misaligned atomic regression randomization failed")

        txn.id = next_id[CPU_REQ_ID_W-1:0];
        next_id++;

        finish_item(txn);

        send_txn("misaligned_read_lo", 0, 'h078, CPU_LOAD);
        send_txn("misaligned_read_hi", 0, 'h080, CPU_LOAD);

    endtask


    /*
     * Random traffic
     *
     * Broad constrained random traffic over legal requests
     * Targets unexpected interactions not covered by individually directed scenarios
     */
    virtual task random_stress(int unsigned count);

        repeat (count)
            send_random();

    endtask


    /*
     * Hot line constrained random traffic
     *
     * Random traffic targeted on a small address region
     * Targets bugs caused by frequent ownership changes and repeated contention on the same lines
     */
    virtual task hot_line_stress(int unsigned count);
        cache_txn txn;

        repeat (count) begin

            txn = cache_txn::type_id::create("hot_line_txn");
            start_item(txn);

            if (!txn.randomize() with {
                txn.addr inside {
                    'h100,
                    'h140,
                    'h180,
                    'h1c0
                };
            })
                `uvm_fatal("CACHE_SEQ",
                           "Hot-line randomization failed")

            txn.id = next_id[CPU_REQ_ID_W-1:0];
            next_id++;

            finish_item(txn);

        end
    endtask


    /*
     * Same line constrained random traffic
     *
     * Random accesses to different words in the same 64B line
     * Targets true-sharing and false-sharing bugs caused by line level coherence interactions
     */
    virtual task same_line_stress(int unsigned count);
        cache_txn txn;

        repeat (count) begin

            txn = cache_txn::type_id::create("same_line_txn");
            start_item(txn);

            if (!txn.randomize() with {
                txn.addr inside {
                    'h200,
                    'h208,
                    'h210,
                    'h218,
                    'h220,
                    'h228,
                    'h230,
                    'h238
                };
            })
                `uvm_fatal("CACHE_SEQ", "Same line randomization failed")

            txn.id = next_id[CPU_REQ_ID_W-1:0];
            next_id++;

            finish_item(txn);

        end
    endtask


    /*
     * Same set constrained random traffic
     *
     * Random traffic targeted on lines mapping to the same set
     * Targets replacement, dirty eviction, and metadata bugs under sustained associativity pressure
     */
    virtual task same_set_stress(int unsigned count);
        cache_txn txn;

        repeat (count) begin

            txn = cache_txn::type_id::create("same_set_txn");
            start_item(txn);

            if (!txn.randomize() with {
                txn.addr inside {
                    'h0000,
                    'h1000,
                    'h2000,
                    'h3000,
                    'h4000,
                    'h5000
                };
            })
                `uvm_fatal("CACHE_SEQ", "Same set randomization failed")

            txn.id = next_id[CPU_REQ_ID_W-1:0];
            next_id++;

            finish_item(txn);

        end
    endtask


    virtual task body();

        next_id = 0;

        cold_miss_hit_case();
        shared_read_case();
        shared_to_modified_case();
        dirty_to_reader_case();
        dirty_to_writer_case();
        ownership_ping_pong_case();
        false_sharing_case();
        lr_sc_success_case();
        lr_sc_interference_case();
        amo_modified_hit_case();
        amo_upgrade_case();
        amo_ownership_transfer_case();
        amo_operation_case();
        read_exclusive_case();
        uncacheable_atomic_case();
        back_to_back_conflict_case();
        dirty_eviction_case();
        dirty_eviction_remote_case();
        misaligned_atomic_regression_case();

        random_stress(1000);
        hot_line_stress(2000);
        same_line_stress(1500);
        same_set_stress(1000);
        random_stress(2000);

    endtask

endclass : cache_seq
