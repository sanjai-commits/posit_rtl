`timescale 1ns/1ps

module posit_top_tb;

    parameter int N  = 8;
    parameter int ES = 2;
    parameter int MANT_WIDTH = 4;

    // DUT inputs
    logic [N-1:0] posit_valA_i;
    logic [N-1:0] posit_valB_i;

    // DUT outputs
    logic signed [31:0] p_val_o;

    logic signed [5:0] scale_valA;
    logic [N-5:0]      mantissaA;

    logic signed [5:0] scale_valB;
    logic [N-5:0]      mantissaB;

    // ---------- DUT ------------------------------
    posit_top #(
        .N(N),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH)
    ) dut (
        .posit_valA_i (posit_valA_i),
        .posit_valB_i (posit_valB_i),
        .p_val_o      (p_val_o),
        .scale_valA   (scale_valA),
        .mantissaA    (mantissaA),
        .scale_valB   (scale_valB),
        .mantissaB    (mantissaB)
    );

    // ---------- Task -----------------------------
    task automatic apply_test(input logic [N-1:0] a,
                              input logic [N-1:0] b);
        begin
            posit_valA_i = a;
            posit_valB_i = b;
            #10;

            $display("TIME=%0t | A=%b | B=%b | OUT=%0d | scale_A=%0d | man_A=%b | scale_B=%0d | man_B=%b",
                      $time, a, b, p_val_o,
                      scale_valA, mantissaA,
                      scale_valB, mantissaB);
        end
    endtask

    // ---------- Initial block --------------------
    initial begin
        $display("------ POSIT MULTIPLIER TEST ------");

        // Dump waves (GTKWave / others)
        $dumpfile("posit_tb.vcd");
        $dumpvars(0, posit_top_tb);

        // ---------------- Basic Cases ------------
        apply_test(8'b1111_1111, 8'b1111_1111);

        // Uncomment as needed
        // apply_test(8'b1110_1110, 8'b1000_1001);
        // apply_test(8'b00000000, 8'b00000000);
        // apply_test(8'b01000000, 8'b01000000);

        // ---------------- Random Cases -----------
        // repeat (10) begin
        //     apply_test($urandom, $urandom);
        // end

        // ---------------- Edge Cases -------------
        // apply_test(8'b10000000, 8'b01000000); // NaR * 1
        // apply_test(8'b01111111, 8'b01111111); // max * max

        $display("------ TEST COMPLETE ------");
        $finish;
    end

endmodule