module posit_encoder_tb;
 parameter             N  = 8;
 parameter             ES = 2;
 parameter             MANT_WIDTH = 4;

reg signed [7:0] kA;
reg [2*MANT_WIDTH-1:0] frac64Z;
wire [N-1:0] posit_val_o;

reg clk;

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end


posit_encoder #(
        .N(N),
        .ES(ES)
    )inst1(
        .kA(kA),
        .frac64Z(frac64Z),
        .posit_val_o(posit_val_o)
    );

initial begin
//    kA = -3; #10;
//    kA = -2; #10;
//    kA = -1; #10;
//    kA = 0;  #10;
     kA = 1; 
     frac64Z = 8'b0100_1000;
     #50;
//    kA = 2;  #10;
//    kA = 3;  #10;

$finish;
end

endmodule