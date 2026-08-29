import uvm_pkg::*;
`include "uvm_macros.svh"

import core_pkg::*;
import cache_pkg::*;
import interface_pkg::*;
import coherency_pkg::*;

class cache_txn extends uvm_sequence_item;

    rand bit            [CACHE_ID_W-1:0]   cache_id;
    rand bit            [PHY_ADDR_W-1:0]   addr;
    rand cpu_mem_op_e                      op;
    rand mem_type_e                        mem_type;
    rand bit            [2:0]              size;
    rand bit            [XLEN-1:0]         wdata;
    rand bit            [XLEN/8-1:0]       wstrb;
    rand bit            [XLEN-1:0]         compare_data;
    bit                 [CPU_REQ_ID_W-1:0] id;
    bit                 [XLEN-1:0]         rdata;
    bit                                    atomic_success;


    constraint c_cache_id {
        cache_id < NUM_CACHES;
    }

    constraint c_address {
        addr < 64 * MEM_SIZE;
    }

    constraint c_size {
        size inside {[0:3]};
    }

    constraint c_word_boundary {
        if ((mem_type == MEM_WB) && !cpu_op_is_atomic(op))
            addr[2:0] + (1 << size) <= XLEN / 8;
    }

    constraint c_default_op {
        soft op inside {
            CPU_LOAD,
            CPU_STORE
        };
    }

    constraint c_default_mem_type {
        soft mem_type == MEM_WB;
    }

    constraint c_atomic {
        if (op inside {
            CPU_AMO_XCHG,
            CPU_AMO_ADD,
            CPU_AMO_SUB,
            CPU_AMO_AND,
            CPU_AMO_OR,
            CPU_AMO_XOR,
            CPU_AMO_NOT,
            CPU_AMO_NEG,
            CPU_AMO_CMPXCHG
        }) {
            addr[2:0] == 3'b000;
            size      == 3;
            wstrb     == '1;
        }
    }

    constraint c_strobe {
        if (op inside {
            CPU_STORE,
            CPU_SC,
            CPU_AMO_XCHG,
            CPU_AMO_ADD,
            CPU_AMO_SUB,
            CPU_AMO_AND,
            CPU_AMO_OR,
            CPU_AMO_XOR,
            CPU_AMO_NOT,
            CPU_AMO_NEG,
            CPU_AMO_CMPXCHG
        }) {
            wstrb == ((1 << (1 << size)) - 1);
        }
        else {
            wstrb == '0;
        }
    }

    `uvm_object_utils_begin(cache_txn)

        `uvm_field_int (cache_id,             UVM_ALL_ON)
        `uvm_field_int (addr,                 UVM_ALL_ON)
        `uvm_field_enum(cpu_mem_op_e, op,     UVM_ALL_ON)
        `uvm_field_enum(mem_type_e, mem_type, UVM_ALL_ON)
        `uvm_field_int (size,                 UVM_ALL_ON)
        `uvm_field_int (wdata,                UVM_ALL_ON)
        `uvm_field_int (wstrb,                UVM_ALL_ON)
        `uvm_field_int (compare_data,         UVM_ALL_ON)
        `uvm_field_int (id,                   UVM_ALL_ON)
        `uvm_field_int (rdata,                UVM_ALL_ON)
        `uvm_field_int (atomic_success,       UVM_ALL_ON)
        
    `uvm_object_utils_end


    function new(string name = "cache_txn");
        super.new(name);
    endfunction

endclass : cache_txn
