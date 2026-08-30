// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table internal header
//
// Internal details; most calling programs do not need this header,
// unless using verilator public meta comments.

#ifndef VERILATED_VCOMB_LOOP__SYMS_H_
#define VERILATED_VCOMB_LOOP__SYMS_H_  // guard

#include "verilated.h"

// INCLUDE MODEL CLASS

#include "Vcomb_loop.h"

// INCLUDE MODULE CLASSES
#include "Vcomb_loop___024root.h"

// SYMS CLASS (contains all model state)
class alignas(VL_CACHE_LINE_BYTES)Vcomb_loop__Syms final : public VerilatedSyms {
  public:
    // INTERNAL STATE
    Vcomb_loop* const __Vm_modelp;
    VlDeleter __Vm_deleter;
    bool __Vm_didInit = false;

    // MODULE INSTANCE STATE
    Vcomb_loop___024root           TOP;

    // CONSTRUCTORS
    Vcomb_loop__Syms(VerilatedContext* contextp, const char* namep, Vcomb_loop* modelp);
    ~Vcomb_loop__Syms();

    // METHODS
    const char* name() { return TOP.name(); }
};

#endif  // guard
