module posit_quire_accumulator #(
    parameter N  = 8,
    parameter N_CRT = 8,
    parameter ES = 2,
    parameter MANT_W = 8,
    parameter FRAC_WIDTH = 8,
    parameter Q_DIM      = 512//16*N_CRT
) (
    input                   clk,
    input                   rst_n,
    input                   sign_bit_i,
    input [7:0]             product_i,
    input [3:0]             expA_i,
    input signed [7:0]      kA_i,
    input                   nar_flag_i,
    input                   zero_flag_i,
    input      [Q_DIM-1:0]      q_i,
    
    output  [511:0]         quire_acc_ext_o
    // output reg              quire_nar_o,
    // output reg [Q_DIM-1:0]  quire_acc_o,
    // output reg              carry_acc_o //remove at the end
);
//temp for verification
reg [Q_DIM-1:0]     quire_acc_o;
reg              carry_acc_o;
reg              quire_nar_o;

//--------------------localparam declaration---------------------------
localparam QUIRE_BIAS  = (8*N_CRT) - 16; 

//--------------------wire/reg declaration-----------------------------
wire signed [9:0]           extended_kA;
wire signed [6:0]          scale_val;
wire signed [7:0]          shift_amount;
// wire [Q_DIM-1:0]            product_ext;
reg  [Q_DIM-1:0]            aligned_magnitude;//dimesion should be reduced
wire [Q_DIM-1:0]            aligned_product;//dimesion should be reduced

//----------------------- Scale ---------------------------------------
assign extended_kA = kA_i;

assign scale_val = (extended_kA <<< ES) + expA_i;

assign shift_amount = (QUIRE_BIAS - (FRAC_WIDTH-1)) + scale_val; 

// assign product_ext = {{(Q_DIM-FRAC_WIDTH){1'b0}}, product_i};

always @(*) begin
    if (shift_amount > Q_DIM)
        aligned_magnitude = 0;
    else if (shift_amount < -FRAC_WIDTH)
        aligned_magnitude = 0;
    else
        aligned_magnitude = (shift_amount >= 0) ?
                            (product_i << shift_amount) : 
                            (product_i >> (-shift_amount));
end

//represent aligned product in 2's complement form
// assign aligned_product = sign_bit_i ? (~aligned_magnitude + 1'b1) 
//                                     :   aligned_magnitude;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        quire_acc_o <= {(Q_DIM){1'b0}};
        quire_nar_o <= 1'b0;
        carry_acc_o <= 1'b0;
    end
    else if(nar_flag_i)begin
        quire_acc_o <= {64'h8000_0000_0000_0000, 448'd0};//should upadte
        quire_nar_o <= 1'b1;
        carry_acc_o <= 1'b0;
    end
    else if (zero_flag_i) begin
        quire_acc_o                <= q_i;
        carry_acc_o                <= 1'b0;
        quire_nar_o                <= 1'b0;
    end
    else  begin
        quire_nar_o                <= 1'b0;
        {carry_acc_o, quire_acc_o} <= sign_bit_i ?
                                      ( q_i - aligned_magnitude) : (q_i + aligned_magnitude);
    end
end

assign quire_acc_ext_o = nar_flag_i ? {1'b1,511'd0} : {{213{quire_acc_o[Q_DIM-1]}}, quire_acc_o, 192'd0};
endmodule
