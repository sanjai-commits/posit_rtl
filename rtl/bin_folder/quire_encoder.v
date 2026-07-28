module quire_encoder#(
    parameter N          = 8,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 8,
    parameter Q_DIM      = 16*N
)(
    input  signed [Q_DIM-1:0]          quire_acc_i,
    input                              quire_nar_i,
    output      [N-1:0]                posit_val_o
);

localparam QUIRE_BIAS  = (8*N) - 16; 

//----------------wire/reg declaration---------------------------
wire                           sign_bit_w;
wire [Q_DIM-1:0] 

//------------------sign bit--------------------------------------
assign sign_bit_w = quire_acc_i[Q_DIM-1];



endmodule 
