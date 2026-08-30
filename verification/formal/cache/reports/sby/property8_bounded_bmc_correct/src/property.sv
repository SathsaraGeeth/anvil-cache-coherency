/*
 * LTL: GF(request_i) -> GF(accept_i), for each client i.
 */

`ifndef SYMBIYOSYS_BOUNDED_FAIRNESS

property cache_0_request_recurs;
    @(posedge i_clk) disable iff (!i_rst_n)
    always (s_eventually f_req_valid_0);
endproperty

property cache_1_request_recurs;
    @(posedge i_clk) disable iff (!i_rst_n)
    always (s_eventually f_req_valid_1);
endproperty

property cache_0_eventually_accepted;
    @(posedge i_clk) disable iff (!i_rst_n)
    always (s_eventually (f_req_valid_0 && f_req_ready_0));
endproperty

property cache_1_eventually_accepted;
    @(posedge i_clk) disable iff (!i_rst_n)
    always (s_eventually (f_req_valid_1 && f_req_ready_1));
endproperty

cache_0_request_recurs_assume:
    assume property (cache_0_request_recurs);

cache_1_request_recurs_assume:
    assume property (cache_1_request_recurs);

cache_0_eventually_accepted_assert:
    assert property (cache_0_eventually_accepted);

cache_1_eventually_accepted_assert:
    assert property (cache_1_eventually_accepted);

cache_0_eventually_accepted_cover:
    cover property (cache_0_eventually_accepted);
cache_1_eventually_accepted_cover:
    cover property (cache_1_eventually_accepted);

`else









`ifndef SYMBIYOSYS_COMPATIBLE
property cache_0_service_within_bound;
    @(posedge i_clk) disable iff (!i_rst_n)
    r_wait_0 < FAIR_WAIT_BOUND;
endproperty

property cache_1_service_within_bound;
    @(posedge i_clk) disable iff (!i_rst_n)
    r_wait_1 < FAIR_WAIT_BOUND;
endproperty


cache_0_service_within_bound_assert:
    assert property (cache_0_service_within_bound);

cache_1_service_within_bound_assert:
    assert property (cache_1_service_within_bound);


`else
always_ff @(posedge i_clk) begin
    if (i_rst_n) begin
        cache_0_service_within_bound_compatible_assert:
            assert (r_wait_0 < FAIR_WAIT_BOUND);
        cache_1_service_within_bound_compatible_assert:
            assert (r_wait_1 < FAIR_WAIT_BOUND);
    end
end
`endif

`endif
