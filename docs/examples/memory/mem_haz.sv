/*
 * r_req_addr changes before 
 * the response is produced
 * in WAIT or RESP state
 * which is a HAZARD so you
 * can get wrong data
 */

module mem_haz (
    input  logic       i_clk,
    input  logic       i_rst_n,

    input  logic       i_req_valid,
    output logic       o_req_ready,
    input  logic [7:0] i_req_addr, 

    input  logic       i_resp_ready,
    output logic       o_resp_valid,
    output logic [7:0] o_resp_data
);

    typedef enum logic [1:0] {
        IDLE,
        WAIT,
        RESP
    } state_t;

    logic [7:0] mem [0:255];
    logic [7:0] r_req_addr;
    logic       w_mem_ready;
    state_t     r_state;

    initial begin
        for (int i = 0; i < 256; i++) begin
            mem[i] = i;
        end
    end

    random rand_u (
        .i_clk   (i_clk),
        .i_rst_n (i_rst_n),
        .o_pulse(w_mem_ready)
    );

    assign o_req_ready = (r_state == IDLE);

    always_ff @(posedge i_clk) begin
        if (!i_rst_n) begin
            r_state      <= IDLE;
            r_req_addr   <= '0;
            o_resp_valid <= '0;
            o_resp_data  <= '0;
        end else begin
            /* HAZARD */
            if (i_req_valid) begin
                r_req_addr <= i_req_addr;
            end

            case (r_state)
                IDLE: begin
                    o_resp_valid <= '0;
                    if (i_req_valid) begin
                        r_state    <= WAIT;
                    end
                end

                WAIT: begin
                    if (w_mem_ready) begin
                        o_resp_data  <= mem[r_req_addr];
                        o_resp_valid <= '1;
                        r_state      <= RESP;
                    end
                end

                RESP: begin
                    if (i_resp_ready) begin
                        o_resp_valid <= '0;
                        r_state      <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule: mem_haz
