`default_nettype none
`include "rv16_defs.vh"

// G13/T13: combinational mux in MEM; code 2'b11 must select zero.
module wb_mux (
    input wire [1:0] wb_sel,
    input wire [15:0] mem_result, load_data, csr_rdata,
    output reg [15:0] wdata
);
    always @* begin
        wdata = 16'd0;
        case (wb_sel)
            `WB_EX:  wdata = mem_result;
            `WB_MEM: wdata = load_data;
            `WB_CSR: wdata = csr_rdata;
            default: wdata = 16'd0;
        endcase
    end
endmodule
`default_nettype wire
