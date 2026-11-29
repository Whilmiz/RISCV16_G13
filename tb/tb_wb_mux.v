`default_nettype none
`timescale 1ns/1ps
`include "rv16_defs.vh"
module tb_wb_mux;
    reg [1:0] wb_sel;
    reg [15:0] mem_result, load_data, csr_rdata;
    wire [15:0] wdata;
    reg [15:0] expected;
    integer errors, i, sel, tests;
    reg [31:0] rnd;

    wb_mux dut (.wb_sel(wb_sel),.mem_result(mem_result),
                .load_data(load_data),.csr_rdata(csr_rdata),.wdata(wdata));



task evaluate;
    begin
        case (wb_sel)
            `WB_EX:   expected = mem_result;
            `WB_MEM:  expected = load_data;
            `WB_CSR:  expected = csr_rdata;
            default:  expected = 16'd0;
        endcase

        #1;
        tests = tests + 1;

        if (wdata !== expected) begin
            errors = errors + 1;
            if (errors <= 12)
                $display("Mismatch: select=%b actual=%h expected=%h",
                         wb_sel, wdata, expected);
        end
    end
endtask


    initial begin
        errors=0; tests=0; wb_sel=0;
        mem_result=16'h1234; load_data=16'hABCD; csr_rdata=16'h55AA;
        rnd=32'h1300D13;
        $dumpfile("tb_wb_mux.vcd");
        $dumpvars(0,tb_wb_mux);
        $display("T13-3: all four select values, including reserved 2'b11");
        for (sel=0;sel<4;sel=sel+1) begin
            wb_sel=sel;
            evaluate;
        end
        // Only the directed VCD is needed for a compact inspection waveform.
        $dumpoff;
        for (i=0;i<1000;i=i+1) begin
            rnd = rnd * 32'd1664525 + 32'd1013904223;
            mem_result = rnd[15:0];
            rnd = rnd * 32'd1664525 + 32'd1013904223;
            load_data = rnd[15:0];
            rnd = rnd * 32'd1664525 + 32'd1013904223;
            csr_rdata = rnd[15:0];
            for (sel=0;sel<4;sel=sel+1) begin
                wb_sel=sel;
                evaluate;
            end
        end
        $display("Checked %0d mux cases",tests);
        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d errors",errors);
        $finish;
    end
endmodule
`default_nettype wire
