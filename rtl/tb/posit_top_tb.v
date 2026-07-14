`timescale 1ns/1ps

module tb_posit_mac_quire;

localparam N          = 8;
localparam ES         = 2;
localparam MANT_WIDTH = 4;
localparam FRAC_WIDTH = 8;
localparam Q_DIM      = 107;

reg             clk;
reg             rst_n;
reg  [N-1:0]    posit_valA_i;
reg  [N-1:0]    posit_valB_i;

wire [N-1:0]    posit_val_o;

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
    .posit_val_o(posit_val_o)
);

//-----------------------------------------------------
// Clock generation
//-----------------------------------------------------
initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

//-----------------------------------------------------
// Monitor
//-----------------------------------------------------
initial begin
    $display("Time\tA\tB\tOUT");
    $monitor("%0t\t%h\t%h\t%h",
              $time,
              posit_valA_i,
              posit_valB_i,
              posit_val_o);
end

//-----------------------------------------------------
// Stimulus
//-----------------------------------------------------
initial begin

    rst_n = 0;
    posit_valA_i = 0;
    posit_valB_i = 0;

    repeat(5) @(posedge clk);
    rst_n = 1;

    //-------------------------------------------------
    // Basic test vectors
    //-------------------------------------------------

    // +1 × +1
    @(posedge clk);
    posit_valA_i <= 8'h40;
    posit_valB_i <= 8'h40;

    // +1 × +2
    @(posedge clk);
    posit_valA_i <= 8'h40;
    posit_valB_i <= 8'h50;

    // +2 × +2
    @(posedge clk);
    posit_valA_i <= 8'h50;
    posit_valB_i <= 8'h50;

    // -1 × +1
    @(posedge clk);
    posit_valA_i <= 8'hC0;
    posit_valB_i <= 8'h40;

    // -1 × -1
    @(posedge clk);
    posit_valA_i <= 8'hC0;
    posit_valB_i <= 8'hC0;

    // maxpos
    @(posedge clk);
    posit_valA_i <= 8'h7F;
    posit_valB_i <= 8'h40;

    // minpos
    @(posedge clk);
    posit_valA_i <= 8'h01;
    posit_valB_i <= 8'h40;

    //-------------------------------------------------
    // Random tests
    //-------------------------------------------------
    repeat(50) begin
        @(posedge clk);
        posit_valA_i <= $random;
        posit_valB_i <= $random;
    end

    repeat(20) @(posedge clk);

    $finish;
end

//-----------------------------------------------------
// Optional waveform dump
//-----------------------------------------------------
initial begin
    $dumpfile("tb_posit_mac_quire.vcd");
    $dumpvars(0, tb_posit_mac_quire);
end

endmodule