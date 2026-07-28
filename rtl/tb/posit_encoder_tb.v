`timescale 1ns/1ps

module tb;

parameter N          = 8;
parameter ES         = 2;
parameter FRAC_WIDTH = 64;
parameter Q_DIM      = 107;

reg clk;
reg rst_n;
reg signed [Q_DIM-1:0] quire_acc_i;
reg quire_nar_i;

wire [N-1:0] posit_val_o;

quire_encoder #(
    .N(N),
    .ES(ES),
    .FRAC_WIDTH(FRAC_WIDTH),
    .Q_DIM(Q_DIM)
) dut (
    .clk(clk),
    .rst_n(rst_n),
    .quire_acc_i(quire_acc_i),
    .quire_nar_i(quire_nar_i),
    .posit_val_o(posit_val_o)
);

always #5 clk = ~clk;

initial begin
    clk = 0;
    rst_n = 0;
    quire_acc_i = 0;
    quire_nar_i = 0;

    #20;
    rst_n = 1;

    // Apply one test value
    quire_acc_i = 107'h0000000000000000000000001;   // change this value
    quire_nar_i = 0;

    @(posedge clk);    // Stage 1 register
    @(posedge clk);    // Stage 2 output

    $display("----------------------------");
    $display("Input      = %h", quire_acc_i);
    $display("zeros_q    = %0d", dut.zeros_q);
    $display("zero_count = %0d", dut.zero_count_w);
    $display("shifted    = %0d", dut.shifted_amt);
    $display("kA         = %0d", dut.kA);
    $display("expA       = %0d", dut.expA);
    $display("regA       = %0d", dut.regA);
    $display("frac64     = %h", dut.frac64A_w);
    $display("posit_out  = %h", posit_val_o);

    #10;
    $finish;
end

endmodule