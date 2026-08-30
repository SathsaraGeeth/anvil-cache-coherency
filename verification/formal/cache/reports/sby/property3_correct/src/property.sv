/* LTL: G !exclusive_owner_violation. */

`ifndef SYMBIYOSYS_COMPATIBLE
property directory_exclusive_owner_invariant;
    @(posedge i_clk) disable iff (!i_rst_n)
    always !f_exclusive_violation;
endproperty

directory_exclusive_owner_invariant_assert:
    assert property (directory_exclusive_owner_invariant);





`else
always_ff @(posedge i_clk)
    if (i_rst_n)
        directory_exclusive_owner_invariant_assert:
            assert (!f_exclusive_violation);
`endif
