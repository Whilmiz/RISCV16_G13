`default_nettype none
`timescale 1ns/1ps
`include "rv16_defs.vh"


module tb_forward_unit;
    reg        clk;
    reg  [3:0] ex_rs1, ex_rs2, mem_rd, wb_rd;
    reg        mem_rf_wen, wb_rf_wen;
    wire [1:0] fwd_a, fwd_b;
    integer    errors, tests, a, b, m, w, en;
    reg  [1:0] exp_a, exp_b;

    forward_unit dut (
        .ex_rs1(ex_rs1), .ex_rs2(ex_rs2),
        .mem_rd(mem_rd), .mem_rf_wen(mem_rf_wen),
        .wb_rd(wb_rd),   .wb_rf_wen(wb_rf_wen),
        .fwd_a(fwd_a),   .fwd_b(fwd_b)
    );

   
    initial clk = 1'b0;
    always #5 clk = ~clk;

   
    function [1:0] reference;
        input [3:0] source_reg, mem_dest, wb_dest;
        input       mem_enable, wb_enable;
        begin
            reference = `FWD_RF;
            if (source_reg != 4'd0) begin
                if (mem_enable && (source_reg == mem_dest))
                    reference = `FWD_MEM;
                else if (wb_enable && (source_reg == wb_dest))
                    reference = `FWD_WB;
            end
        end
    endfunction

   
    task evaluate;
        begin
            #1;
            exp_a = reference(ex_rs1, mem_rd, wb_rd, mem_rf_wen, wb_rf_wen);
            exp_b = reference(ex_rs2, mem_rd, wb_rd, mem_rf_wen, wb_rf_wen);
            tests = tests + 1;
            if ((fwd_a !== exp_a) || (fwd_b !== exp_b)) begin
                errors = errors + 1;
                if (errors <= 12)
                    $display("Mismatch #%0d: rs=%0d,%0d MEM(rd=%0d,we=%b) WB(rd=%0d,we=%b) actual=%b,%b expected=%b,%b",
                        errors, ex_rs1, ex_rs2, mem_rd, mem_rf_wen, wb_rd, wb_rf_wen,
                        fwd_a, fwd_b, exp_a, exp_b);
            end
        end
    endtask

    
    task diagram_cycle;
        input [8*2-1:0] name;
        input [3:0] rs1, rs2, mrd, wrd;
        input       mwe, wwe;
        input [1:0] diag_a, diag_b;
        begin
            @(posedge clk);
            ex_rs1 = rs1; ex_rs2 = rs2; mem_rd = mrd; wb_rd = wrd;
            mem_rf_wen = mwe; wb_rf_wen = wwe;
            evaluate;
            if ((fwd_a !== diag_a) || (fwd_b !== diag_b)) begin
                errors = errors + 1;
                $display("Diagram mismatch in %0s: actual=%b,%b diagram=%b,%b",
                         name, fwd_a, fwd_b, diag_a, diag_b);
            end
            $display("T13-2 diagram %0s: mem_rd=%0d wb_rd=%0d -> fwd_a=%b fwd_b=%b",
                     name, mrd, wrd, fwd_a, fwd_b);
        end
    endtask

    initial begin
        ex_rs1 = 0; ex_rs2 = 0; mem_rd = 0; wb_rd = 0;
        mem_rf_wen = 0; wb_rf_wen = 0; errors = 0; tests = 0;
        $dumpfile("tb_forward_unit.vcd");
        $dumpvars(0, tb_forward_unit);

      
        diagram_cycle("I2", 4'd1, 4'd3, 4'd1, 4'd0, 1'b1, 1'b0, `FWD_MEM, `FWD_RF );
        diagram_cycle("I3", 4'd1, 4'd2, 4'd2, 4'd1, 1'b1, 1'b1, `FWD_WB,  `FWD_MEM);
        diagram_cycle("I4", 4'd1, 4'd0, 4'd4, 4'd2, 1'b1, 1'b1, `FWD_RF,  `FWD_RF );
        diagram_cycle("I5", 4'd4, 4'd4, 4'd5, 4'd4, 1'b1, 1'b1, `FWD_WB,  `FWD_WB );
        @(posedge clk); #1;   

        // ---- T13-2 directed corner cases ----
        $display("T13-2: priority, x0 exclusion, enable=0, held WB on freeze");
        @(posedge clk);
        ex_rs1 = 4'd5; ex_rs2 = 4'd5; mem_rd = 4'd5; wb_rd = 4'd5;
        mem_rf_wen = 1; wb_rf_wen = 1; evaluate;          
        @(posedge clk);
        ex_rs1 = 4'd0; ex_rs2 = 4'd0; mem_rd = 4'd0; wb_rd = 4'd0; evaluate; 
        @(posedge clk);
        ex_rs1 = 4'd5; ex_rs2 = 4'd5; mem_rd = 4'd5; wb_rd = 4'd5;
        mem_rf_wen = 0; wb_rf_wen = 1; evaluate;          
        @(posedge clk);
        mem_rf_wen = 1; wb_rf_wen = 0; evaluate;
        @(posedge clk);
        mem_rf_wen = 0; wb_rf_wen = 0; evaluate;
        @(posedge clk); #1;

        // ---- T13-1  ----
        $dumpoff;
        $display("T13-1: exhaustive 16^4 * 4 = 262144 input combinations");
        for (a = 0; a < 16; a = a + 1)
            for (b = 0; b < 16; b = b + 1)
                for (m = 0; m < 16; m = m + 1)
                    for (w = 0; w < 16; w = w + 1)
                        for (en = 0; en < 4; en = en + 1) begin
                            ex_rs1 = a; ex_rs2 = b; mem_rd = m; wb_rd = w;
                            mem_rf_wen = en[1]; wb_rf_wen = en[0];
                            evaluate;
                        end
        $display("Checked %0d cases (%0d directed + 262144 exhaustive)", tests, tests - 262144);
        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
`default_nettype wire
