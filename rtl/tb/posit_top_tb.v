`timescale 1ns/1ps

module tb_posit_top;

parameter N  = 8;
parameter ES = 2;
parameter MANT_WIDTH = 4;

reg             clk;
reg             rst_n;
reg  [N-1:0]    posit_valA_i;
reg  [N-1:0]    posit_valB_i;

// wire signed [9:0] kA_e_o;
// wire        [9:0] expA_e_o;
// wire        [511:0] quire_acc_o;
wire        [N-1:0]  posit_val_o;

// DUT
posit_mac_quire #(
        .N(N),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH)
    ) dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .posit_valA_i (posit_valA_i),
        .posit_valB_i (posit_valB_i),
        // .kA_e_o  (kA_e_o),
        // .expA_e_o(expA_e_o),
        // .quire_acc_o(quire_acc_o),
        .posit_val_o(posit_val_o)
    );


// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;    // 100 MHz
end

// Stimulus
initial begin

    // Initialize
    rst_n        = 0;
    posit_valA_i = 0;
    posit_valB_i = 0;

    // Hold reset
    #20;
    rst_n = 1;
    
    @(posedge clk);

   posit_valA_i = 8'b0000_0001;
   posit_valB_i = 8'b0000_0001;
    
   @(posedge clk);
   posit_valA_i = 8'b1000_0001;
   posit_valB_i = 8'b0000_0001;
    
   @(posedge clk);
   posit_valA_i = 8'b1000_0010;
   posit_valB_i = 8'b0000_0001;
    
//    @(posedge clk);
//    posit_valA_i = 8'b00101001;
//    posit_valB_i = 8'b00010101;
    
//    //
//    @(posedge clk);
//    posit_valA_i = 8'b00101001;
//    posit_valB_i = 8'b00010110;
    
//    @(posedge clk);
//    posit_valA_i = 8'b00101010;
//    posit_valB_i = 8'b00010100;
    
//    @(posedge clk);
//    posit_valA_i = 8'b00101010;
//    posit_valB_i = 8'b00010101;
    
//    @(posedge clk);
//    posit_valA_i = 8'b00101010;
//    posit_valB_i = 8'b00010110;
    
    
    @(posedge clk);
    $display("--------------------------------");
    $display("A         = 0x%0h", posit_valA_i);
    $display("B         = 0x%0h", posit_valB_i);

    $display("--------------------------------");


    #50;
    $finish;

end

endmodule