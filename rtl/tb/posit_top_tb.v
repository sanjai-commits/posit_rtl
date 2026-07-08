`timescale 1ns/1ps

module tb_posit_mac_quire;

    // Parameters
    parameter N          = 8;
    parameter ES         = 2;
    parameter MANT_WIDTH = 4;
    parameter FRAC_WIDTH = 8;
    parameter Q_DIM      = 16*N;

    // DUT inputs
    reg                 clk;
    reg                 rst_n;
    reg  [N-1:0]        posit_valA_i;
    reg  [N-1:0]        posit_valB_i;

    // DUT outputs
    wire signed [9:0]   kA_e_o;
    wire [N-1:0]        expA_e_o;
    wire [31:0]         regime_e_o;
    wire [63:0]         frac64A_o;

    // Instantiate DUT
    posit_mac_quire #(
        .N(N),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH),
        .FRAC_WIDTH(FRAC_WIDTH),
        .Q_DIM(Q_DIM)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .posit_valA_i(posit_valA_i),
        .posit_valB_i(posit_valB_i),

        .kA_e_o(kA_e_o),
        .expA_e_o(expA_e_o),
        .regime_e_o(regime_e_o),
        .frac64A_o(frac64A_o)
    );

    //---------------- Clock Generation ----------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk;   // 100 MHz
    end

    //---------------- Stimulus ----------------
    initial begin

        // Initialize
        rst_n        = 0;
        posit_valA_i = 0;
        posit_valB_i = 0;

        // Reset
        #20;
        rst_n = 1;

        // Test Vector 1
        @(posedge clk);
        posit_valA_i <= 8'h40;
        posit_valB_i <= 8'h40;

        // Test Vector 2
        @(posedge clk);
        posit_valA_i <= 8'h50;
        posit_valB_i <= 8'h30;

        // Test Vector 3
        @(posedge clk);
        posit_valA_i <= 8'h7F;
        posit_valB_i <= 8'h01;

        // Test Vector 4
        @(posedge clk);
        posit_valA_i <= 8'h80;   // NaR if using posit8
        posit_valB_i <= 8'h40;

        // Random tests
        repeat (10) begin
            @(posedge clk);
            posit_valA_i <= $random;
            posit_valB_i <= $random;
        end

        #100;
        $finish;
    end

    //---------------- Monitor ----------------
    initial begin
        $display("Time\tA\tB\tkA_e\texpA\tregime\t\tfrac64");
        $monitor("%0t\t%h\t%h\t%0d\t%h\t%h\t%h",
                 $time,
                 posit_valA_i,
                 posit_valB_i,
                 kA_e_o,
                 expA_e_o,
                 regime_e_o,
                 frac64A_o);
    end

    //---------------- Wave Dump ----------------
    initial begin
        $dumpfile("tb_posit_mac_quire.vcd");
        $dumpvars(0, tb_posit_mac_quire);
    end

endmodule