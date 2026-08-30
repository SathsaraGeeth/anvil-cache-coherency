// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table implementation internals

#include "Vcomb_loop__pch.h"
#include "Vcomb_loop.h"
#include "Vcomb_loop___024root.h"

// FUNCTIONS
Vcomb_loop__Syms::~Vcomb_loop__Syms()
{
}

Vcomb_loop__Syms::Vcomb_loop__Syms(VerilatedContext* contextp, const char* namep, Vcomb_loop* modelp)
    : VerilatedSyms{contextp}
    // Setup internal state of the Syms class
    , __Vm_modelp{modelp}
    // Setup module instances
    , TOP{this, namep}
{
        // Check resources
        Verilated::stackCheck(18);
    // Configure time unit / time precision
    _vm_contextp__->timeunit(-12);
    _vm_contextp__->timeprecision(-12);
    // Setup each module's pointers to their submodules
    // Setup each module's pointer back to symbol table (for public functions)
    TOP.__Vconfigure(true);
}
