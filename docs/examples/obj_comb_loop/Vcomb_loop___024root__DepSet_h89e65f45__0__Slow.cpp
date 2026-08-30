// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vcomb_loop.h for the primary calling header

#include "Vcomb_loop__pch.h"
#include "Vcomb_loop__Syms.h"
#include "Vcomb_loop___024root.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vcomb_loop___024root___dump_triggers__stl(Vcomb_loop___024root* vlSelf);
#endif  // VL_DEBUG

VL_ATTR_COLD void Vcomb_loop___024root___eval_triggers__stl(Vcomb_loop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vcomb_loop___024root___eval_triggers__stl\n"); );
    Vcomb_loop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered.setBit(0U, (IData)(vlSelfRef.__VstlFirstIteration));
    vlSelfRef.__VstlTriggered.setBit(1U, ((IData)(vlSelfRef.comb_loop__DOT__loop_signal) 
                                          != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__comb_loop__DOT__loop_signal__0)));
    vlSelfRef.__Vtrigprevexpr___TOP__comb_loop__DOT__loop_signal__0 
        = vlSelfRef.comb_loop__DOT__loop_signal;
    if (VL_UNLIKELY(((1U & (~ (IData)(vlSelfRef.__VstlDidInit)))))) {
        vlSelfRef.__VstlDidInit = 1U;
        vlSelfRef.__VstlTriggered.setBit(1U, 1U);
    }
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vcomb_loop___024root___dump_triggers__stl(vlSelf);
    }
#endif
}
