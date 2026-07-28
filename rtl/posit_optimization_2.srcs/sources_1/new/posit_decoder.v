`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

//Decoder converts the posit format to scale and fraction part
module posit_decoder #(
    parameter       N  = 8,
    parameter       ES = 2
)(
    input           [N-1:0]posit_val_i,
    output                 sign_bit_o,
    output signed   [5:0]  regime_o,
    output          [1:0]  exponent_o,
    output   reg    [N-5:0]mantissa_o
);

// ---------- Wire/Reg declarations -----------------
// wire                sign_bit;
wire [N-1:0]         posit_mag;
wire                 regime_bit;
//wire [2:0]           run_count; // 0 -> 7
reg signed [3:0]     k;         //-8 → +7
wire signed [5:0]    range;     //-24 → +24
wire signed [5:0]    regime;     //-24 → +24

wire [3:0] count;
reg [3:0] count_rem;

reg [ES-1:0]         exponent;
reg [ES-1:0]         exponent_raw;

wire [2:0]           fract_index;
wire signed [3:0]    fract_index_raw;
wire [N-1:0]         fract_mask;
reg  [N-1-5:0]       fract_bits;
reg  [N-1-5:0]       shifted_fract_bits;
reg  [1:0]           shift_amt;
// reg  [N-5:0]         mantissa;

// ---------- sign bit ------------------------------
assign sign_bit_o     = posit_val_i[N-1];

// --- Conversion of -ve number to 2's complement ---
assign posit_mag    = sign_bit_o ? (~posit_val_i + 1'b1) : posit_val_i;

// ---------- k and regime bit -----------------------
assign regime_bit   = posit_mag[N-2];

//leading_bit_detector inst_1(
//        .data_in_i(posit_mag[N-2:0]),
//        .leading_bit_i(regime_bit),
//        .run_count_o(run_count)
//    );

reg [2:0] run_count;
integer i;

always @(*) begin
    run_count = 0;

    for (i = 6; i >= 0; i = i-1) begin
        if (posit_mag[i] == regime_bit)
            run_count = run_count + 1;
        else
            i = -1;          // terminate the loop
    end
end

always @(*) begin
    if(regime_bit) k = run_count-1;
    else           k = -run_count;
end

//count and condition to include/exclude R0_bar count
assign count = (run_count != (N-1)) ? N - 2 - run_count : 0;


// range = k * 2^ES
assign range = k <<< ES;
assign regime = k; 

// ---------- exponent ------------------------------
//achieved dynamic bit slicing with shifting and masking
always @(*) begin
    count_rem = count;
    if(count_rem >= ES)begin
        exponent = (posit_mag >> (N-3-run_count-ES+1)) & ((1'b1<<ES)-1);
        count_rem = count_rem - ES;
    end
    else if (count_rem > 0 && count_rem < ES) begin //consider count is 1 
        exponent_raw = (posit_mag >> (N-3-run_count-count_rem+1)) & ((1'b1<<count_rem)-1);
        exponent = exponent_raw << 1;
        count_rem = 4'd0;
    end
    else begin
        exponent = {ES{1'b0}};
        count_rem = 4'd0;
    end
end

// assign scale_val_o = range + exponent;
assign regime_o = regime;
assign exponent_o = exponent;

// ---------- fraction ------------------------------
assign fract_index_raw = N-3-run_count-ES;//check for case when only one fract bit
assign fract_index = (fract_index_raw < 0) ? 3'd0 : fract_index_raw;
assign fract_mask  = (1 << (fract_index+1)) - 1;

always @(*) begin
    if(fract_index_raw < 0)begin
        fract_bits = 3'd0;
    end
    else begin //when fract is 1/2/3 bits
        fract_bits = posit_mag & fract_mask;//equals  shift_amt[2:0] with mask
    end
end

always @(*) begin
    if(fract_index_raw < 0)
        shift_amt = 0;
    else if(fract_index >= 3)
        shift_amt = 0;
    else
        shift_amt = 3 - (fract_index + 1);

    //to make it align fixed point format
    shifted_fract_bits = fract_bits << shift_amt;
    mantissa_o = {1'b1, shifted_fract_bits};
end

endmodule
