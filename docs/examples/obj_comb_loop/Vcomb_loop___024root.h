// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vcomb_loop.h for the primary calling header

#ifndef VERILATED_VCOMB_LOOP___024ROOT_H_
#define VERILATED_VCOMB_LOOP___024ROOT_H_  // guard

#include "verilated.h"
#include "verilated_timing.h"


class Vcomb_loop__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vcomb_loop___024root final : public VerilatedModule {
  public:

    // DESIGN SPECIFIC STATE
    CData/*0:0*/ comb_loop__DOT__loop_signal;
    CData/*0:0*/ __Vtrigprevexpr___TOP__comb_loop__DOT__loop_signal__0;
    CData/*0:0*/ __VstlDidInit;
    CData/*0:0*/ __VstlFirstIteration;
    CData/*0:0*/ __Vtrigprevexpr___TOP__comb_loop__DOT__loop_signal__1;
    CData/*0:0*/ __VactDidInit;
    CData/*0:0*/ __VactContinue;
    IData/*31:0*/ __VactIterCount;
    VlDelayScheduler __VdlySched;
    VlTriggerVec<2> __VstlTriggered;
    VlTriggerVec<2> __VactTriggered;
    VlTriggerVec<2> __VnbaTriggered;

    // INTERNAL VARIABLES
    Vcomb_loop__Syms* const vlSymsp;

    // CONSTRUCTORS
    Vcomb_loop___024root(Vcomb_loop__Syms* symsp, const char* v__name);
    ~Vcomb_loop___024root();
    VL_UNCOPYABLE(Vcomb_loop___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
