timeunit 1ns;
timeprecision 1ps;

module tb_posit_top;

    parameter int N          = 8;
    parameter int ES         = 2;
    parameter int MANT_WIDTH = 4;

    logic             clk;
    logic             rst_n;
    logic [N-1:0]     posit_valA_i;
    logic [N-1:0]     posit_valB_i;

    logic [511:0]     quire_acc_o;

    // Debug view matching SoftPosit quire_2_t.v[]
    logic [63:0] quire_v [0:7];

    //-----------------------------------------
    // DUT
    //-----------------------------------------
    posit_mac_quire #(
        .N(N),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH)
    ) dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .posit_valA_i (posit_valA_i),
        .posit_valB_i (posit_valB_i),
        .quire_acc_o  (quire_acc_o)
    );

    //-----------------------------------------
    // Split 512-bit quire into 8 x 64-bit words
    //-----------------------------------------
    generate
        for (genvar i = 0; i < 8; i++) begin : GEN_QUIRE_WORDS
            assign quire_v[i] = quire_acc_o[511-(64*i) -: 64];
        end
    endgenerate

    //-----------------------------------------
    // Clock generation
    //-----------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    //-----------------------------------------
    // Debug print task
    //-----------------------------------------
    task automatic print_quire();
        $display("QUIRE:");
        for (int i = 0; i < 8; i++) begin
            $display("v[%0d] = %016h", i, quire_v[i]);
        end
    endtask

    //-----------------------------------------
    // Stimulus
    //-----------------------------------------
    initial begin

        rst_n        = 0;
        posit_valA_i = '0;
        posit_valB_i = '0;

        repeat (2) @(posedge clk);
        rst_n = 1;

        //-------------------------------------
        // Test 1
        //-------------------------------------
        posit_valA_i = 8'h7F;
        posit_valB_i = 8'h67;

        @(posedge clk);

        $display("\n==============================");
        $display("A = %02h", posit_valA_i);
        $display("B = %02h", posit_valB_i);
        @(posedge clk);
        print_quire();
        $display("==============================");

        #20;
        $finish;
    end

endmodule
