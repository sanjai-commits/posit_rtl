`timescale 1ns/1ps

module posit_top_tb;

parameter N  = 8;
parameter ES = 2;
parameter MANT_WIDTH = 4;

// DUT inputs
reg  [N-1:0] posit_valA_i;
reg  [N-1:0] posit_valB_i;

// DUT output
// wire signed [31:0] p_val_o;

//  wire signed [5:0] scale_valA;
//  wire [N-5:0] mantissaA;

//  wire signed [5:0] scale_valB;
//  wire [N-5:0] mantissaB;
wire sign_bit_o;
wire [3:0] expA_o;
wire signed [7:0] kA_o;
wire [63:0] product_o;

// Instantiate DUT
posit_top #(
    .N(N),
    .ES(ES),
    .MANT_WIDTH(MANT_WIDTH)
) dut (
    .posit_valA_i(posit_valA_i),
    .posit_valB_i(posit_valB_i),
    .sign_bit_o(sign_bit_o),
    .expA_o(expA_o),
    .kA_o(kA_o),
    .product_o(product_o)
    // .p_val_o(p_val_o),
    // .scale_valA(scale_valA),
    // .mantissaA(mantissaA),
    // .scale_valB(scale_valB),
    // .mantissaB(mantissaB)
);

// -------------------- Task --------------------
task apply_test(input [N-1:0] a, input [N-1:0] b);
begin
    posit_valA_i = a;
    posit_valB_i = b;
    #10;
    
    $display("Finish");
    // $display("TIME=%0t | A=%b | B=%b | OUTPUT=%0d | scale_A=%b | Man_A=%b | scale_B=%b | Man_B=%b" ,
    //           $time, a, b, p_val_o, scale_valA, mantissaA,scale_valB, mantissaB);
end
endtask

// -------------------- Initial Block --------------------
initial begin
    $display("------ POSIT MULTIPLIER TEST ------");

    // Dump waves (for GTKWave / Vivado)
    $dumpfile("posit_tb.vcd");
    $dumpvars(0, posit_top_tb);

    // ---------------- Basic Cases ----------------
    apply_test( 8'b0001_0010, 8'b0111_0111);
//    apply_test(8'b0111_0111, 8'b0001_0101 );

    // ---------------- Random Cases ----------------
//    repeat (10) begin
//        apply_test($random, $random);
//    end

    // ---------------- Edge Cases ----------------
//    apply_test(8'b10000000, 8'b01000000); // NaR * 1
//    apply_test(8'b01111111, 8'b01111111); // max * max
//    apply_test(8'b11111111, 8'b11111111); // negative extreme

    $display("------ TEST COMPLETE ------");
    $finish;
end

endmodule