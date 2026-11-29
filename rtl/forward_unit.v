`default_nettype none
`include "rv16_defs.vh"

// G13/T13: combinational forwarding selector (exact handbook port contract).
// MEM > WB > register file. Use *_rf_wen, NEVER pipeline valid here:
// during bus freeze the MEM/WB payload is held while valid may be zero.
module forward_unit (
    input wire [3:0] ex_rs1, ex_rs2,
    input wire [3:0] mem_rd,
    input wire       mem_rf_wen,
    input wire [3:0] wb_rd,
    input wire       wb_rf_wen,
    output reg [1:0] fwd_a, fwd_b
);
    always @* begin
        fwd_a = `FWD_RF;
        fwd_b = `FWD_RF;

        if (mem_rf_wen && (mem_rd != 4'd0) && (mem_rd == ex_rs1))
            fwd_a = `FWD_MEM;
        else if (wb_rf_wen && (wb_rd != 4'd0) && (wb_rd == ex_rs1))
            fwd_a = `FWD_WB;
        else 
            fwd_a = `FWD_RF;


        if (mem_rf_wen && (mem_rd != 4'd0) && (mem_rd == ex_rs2))
            fwd_b = `FWD_MEM;
        else if (wb_rf_wen && (wb_rd != 4'd0) && (wb_rd == ex_rs2))
            fwd_b = `FWD_WB;
        else
            fwd_b = `FWD_RF;

    end
endmodule
`default_nettype wire
