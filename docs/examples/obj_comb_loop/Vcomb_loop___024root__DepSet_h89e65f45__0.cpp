// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vcomb_loop.h for the primary calling header

#include "Vcomb_loop__pch.h"
#include "Vcomb_loop__Syms.h"
#include "Vcomb_loop___024root.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vcomb_loop___024root___dump_triggers__act(Vcomb_loop___024root* vlSelf);
#endif  // VL_DEBUG

void Vcomb_loop___024root___eval_triggers__act(Vcomb_loop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vcomb_loop___024root___eval_triggers__act\n"); );
    Vcomb_loop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered.setBit(0U, ((IData)(vlSelfRef.comb_loop__DOT__loop_signal) 
                                          != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__comb_loop__DOT__loop_signal__1)));
    vlSelfRef.__VactTriggered.setBit(1U, vlSelfRef.__VdlySched.awaitingCurrentTime());
    vlSelfRef.__Vtrigprevexpr___TOP__comb_loop__DOT__loop_signal__1 
        = vlSelfRef.comb_loop__DOT__loop_signal;
    if (VL_UNLIKELY(((1U & (~ (IData)(vlSelfRef.__VactDidInit)))))) {
        vlSelfRef.__VactDidInit = 1U;
        vlSelfRef.__VactTriggered.setBit(0U, 1U);
    }
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vcomb_loop___024root___dump_triggers__act(vlSelf);
    }
#endif
}
