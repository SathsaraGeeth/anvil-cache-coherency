// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vcomb_loop__pch.h"

//============================================================
// Constructors

Vcomb_loop::Vcomb_loop(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vcomb_loop__Syms(contextp(), _vcname__, this)}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

Vcomb_loop::Vcomb_loop(const char* _vcname__)
    : Vcomb_loop(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vcomb_loop::~Vcomb_loop() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vcomb_loop___024root___eval_debug_assertions(Vcomb_loop___024root* vlSelf);
#endif  // VL_DEBUG
void Vcomb_loop___024root___eval_static(Vcomb_loop___024root* vlSelf);
void Vcomb_loop___024root___eval_initial(Vcomb_loop___024root* vlSelf);
void Vcomb_loop___024root___eval_settle(Vcomb_loop___024root* vlSelf);
void Vcomb_loop___024root___eval(Vcomb_loop___024root* vlSelf);

void Vcomb_loop::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vcomb_loop::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    Vcomb_loop___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        vlSymsp->__Vm_didInit = true;
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        Vcomb_loop___024root___eval_static(&(vlSymsp->TOP));
        Vcomb_loop___024root___eval_initial(&(vlSymsp->TOP));
        Vcomb_loop___024root___eval_settle(&(vlSymsp->TOP));
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    Vcomb_loop___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool Vcomb_loop::eventsPending() { return !vlSymsp->TOP.__VdlySched.empty(); }

uint64_t Vcomb_loop::nextTimeSlot() { return vlSymsp->TOP.__VdlySched.nextTimeSlot(); }

//============================================================
// Utilities

const char* Vcomb_loop::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void Vcomb_loop___024root___eval_final(Vcomb_loop___024root* vlSelf);

VL_ATTR_COLD void Vcomb_loop::final() {
    Vcomb_loop___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vcomb_loop::hierName() const { return vlSymsp->name(); }
const char* Vcomb_loop::modelName() const { return "Vcomb_loop"; }
unsigned Vcomb_loop::threads() const { return 1; }
void Vcomb_loop::prepareClone() const { contextp()->prepareClone(); }
void Vcomb_loop::atClone() const {
    contextp()->threadPoolpOnClone();
}
