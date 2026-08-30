// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vcomb_loop.h for the primary calling header

#include "Vcomb_loop__pch.h"
#include "Vcomb_loop__Syms.h"
#include "Vcomb_loop___024root.h"

void Vcomb_loop___024root___ctor_var_reset(Vcomb_loop___024root* vlSelf);

Vcomb_loop___024root::Vcomb_loop___024root(Vcomb_loop__Syms* symsp, const char* v__name)
    : VerilatedModule{v__name}
    , __VdlySched{*symsp->_vm_contextp__}
    , vlSymsp{symsp}
 {
    // Reset structure values
    Vcomb_loop___024root___ctor_var_reset(this);
}

void Vcomb_loop___024root::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

Vcomb_loop___024root::~Vcomb_loop___024root() {
}
