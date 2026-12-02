// ============================================================================
// register.sv - Registrador parametrizado com enable e reset
//   ASYNC_RESET = 0 : reset SINCRONO  
//   ASYNC_RESET = 1 : reset ASSINCRONO
//   Reset ativo em nivel ALTO.
// ============================================================================
module register #(
        parameter               WIDTH       = 8,
        parameter               ASYNC_RESET = 1'b0,
        parameter  [WIDTH-1:0]  RESET_VALUE = 0
    ) (
        input  logic             clk,
        input  logic             rst,
        input  logic             en,
        input  logic [WIDTH-1:0] d,
        output logic [WIDTH-1:0] q
    );
    
    generate
        if (ASYNC_RESET) begin : g_async
            always_ff @(posedge clk or posedge rst)
                if (rst)     q <= RESET_VALUE;
                else if (en) q <= d;
        end else begin : g_sync
            always_ff @(posedge clk)
                if (rst)     q <= RESET_VALUE;
                else if (en) q <= d;
        end
    endgenerate

endmodule
