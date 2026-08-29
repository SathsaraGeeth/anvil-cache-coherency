interface cache_subsystem_if;

    import core_pkg::*;
    import cache_pkg::*;
    import interface_pkg::*;
    import coherency_pkg::*;

    logic       clk;
    logic       rst_n;
    cpu_req_t   cpu_req       [NUM_CACHES-1:0];
    logic       cpu_req_valid [NUM_CACHES-1:0];
    logic       cpu_req_ready [NUM_CACHES-1:0];
    cpu_rsp_t   cpu_rsp       [NUM_CACHES-1:0];
    logic       cpu_rsp_valid [NUM_CACHES-1:0];
    logic       cpu_rsp_ready [NUM_CACHES-1:0];
    mem_req_t   mem_req;
    logic       mem_req_valid;
    logic       mem_req_ready;
    mem_rsp_t   mem_rsp;
    logic       mem_rsp_valid;
    logic       mem_rsp_ready;

endinterface: cache_subsystem_if
