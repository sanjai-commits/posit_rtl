`timescale 1ns/1ps

module tb_quire_encoder;

    // Parameters
    parameter N      = 8;
    parameter ES     = 2;
    parameter FRAC_W = 64;
    parameter Q_DIM  = 128;

    // Inputs
    reg  [Q_DIM-1:0] quire_acc_i;
    reg              quire_nar_i;

    // Outputs
    wire signed [9:0] kA_e_o;
    wire [N-1:0]      expA_e_o;
    wire [31:0]       regime_e_o;
    wire [FRAC_W-1:0] frac64A_o;

    // DUT
    quire_encoder #(
        .N(N),
        .ES(ES),
        .FRAC_W(FRAC_W),
        .Q_DIM(Q_DIM)
    ) dut (
        .quire_acc_i (quire_acc_i),
        .quire_nar_i (quire_nar_i),
        .kA_e_o      (kA_e_o),
        .expA_e_o    (expA_e_o),
        .regime_e_o  (regime_e_o),
        .frac64A_o   (frac64A_o)
    );

    // Stimulus
    initial begin

        // Test 1: Zero quire
        quire_acc_i = 128'd0;
        quire_nar_i = 1'b0;
        #10;

        // Test 2: Positive value
        quire_acc_i = 128'h0000_0000_0000_0001_0000_0000_0000_0000;
        #10;

        // Test 3: Negative value (MSB set)
        quire_acc_i = 128'h8000_0000_0000_0000_0000_0000_0000_0000;
        #10;

        // Test 4: Random value
        quire_acc_i = 128'h1234_5678_9ABC_DEF0_1357_2468_ABCD_EF01;
        #10;

        // Test 5: All ones
        quire_acc_i = {Q_DIM{1'b1}};
        #10;

        // Test 6: NaR
        quire_nar_i = 1'b1;
        quire_acc_i = 128'd0;
        #10;

        $finish;
    end

    // Monitor
    initial begin
        $display("Time\tNaR\tSign\tQuire");
        $monitor("%0t\t%b\t%b\t%h",
                 $time,
                 quire_nar_i,
                 quire_acc_i[Q_DIM-1],
                 quire_acc_i);
    end

    // Wave dump
    initial begin
        $dumpfile("tb_quire_encoder.vcd");
        $dumpvars(0, tb_quire_encoder);
    end

endmodule