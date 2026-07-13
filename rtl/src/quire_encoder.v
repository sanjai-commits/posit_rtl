module quire_encoder#(
    parameter N          = 8,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 64,
    parameter Q_DIM      = 16*N
)(
    input signed [Q_DIM-1:0]    quire_acc_i,
    input                       quire_nar_i,
    output signed [31:0]        kA_e_o, 
    output [31:0]               expA_e_o, 
    output [31:0]               regime_e_o,
    output [63:0]               frac64A_o 

);
//----------------local parameter--------------------------
localparam Q_DIM_ORG   = 16*N;
localparam QUIRE_BIAS  = (8*N) - 16; 

//----------------wire/reg declaration---------------------
wire                           sign_bit_w;
wire [Q_DIM-1:0]               quire_acc_w;
wire [Q_DIM-1:0]               normalized_w;

wire [Q_DIM_ORG-1:0]           quire_ext_w;
wire                           all_zero_w;
wire [$clog2(Q_DIM_ORG)-1 : 0] zeros_w;
wire [$clog2(Q_DIM)-1 : 0]     zero_count_w;
wire                           quire_zero_flag;

wire [FRAC_WIDTH-1:0]          frac64A_w;
wire [Q_DIM-1:0]               mask;

wire                           sticky_bit_flag;

wire signed [9:0]             shifted_amt;
wire signed [9:0]             kA;       
reg [N-1:0]                   expA;

reg [9:0]                     regA;
reg                           regSA;

reg [7:0]                     regime;     //both sign and regime binded 6 or 7 bits

//----------------sign extraction--------------------------
assign sign_bit_w =  quire_acc_i[Q_DIM-1];

//As quire is in 2's complement form, convert them to magnitude
assign quire_acc_w = sign_bit_w ? (-quire_acc_i) : quire_acc_i;

//to encode the not a power of 2 numbers
assign quire_ext_w = (Q_DIM == Q_DIM_ORG) ? quire_acc_w : { {(Q_DIM_ORG-Q_DIM){1'b0}}, quire_acc_w};

leading_zero_counter #(
    .WIDTH(Q_DIM_ORG),
    .OUT_W( $clog2(Q_DIM_ORG))
)leading_zero_counter_i(
        .data_i(quire_ext_w),
        .count_o(zeros_w),
        .all_zero_o(all_zero_w)
);

assign zero_count_w    = all_zero_w ? Q_DIM : (zeros_w -(Q_DIM_ORG - Q_DIM));
assign quire_zero_flag = all_zero_w;


//----------------frac extraction--------------------------
// assign frac64A_w       = quire_acc_w >>> (Q_DIM - FRAC_WIDTH - zero_count_w);
assign normalized_w = quire_acc_w << zero_count_w;

assign frac64A_w = normalized_w[(Q_DIM-1) -: FRAC_WIDTH];

//----------------regime extraction------------------------
assign shifted_amt     = (Q_DIM-1) - zero_count_w;

assign kA          =  (shifted_amt >=0) ? (shifted_amt - QUIRE_BIAS) >> ES 
                                        : ((-shifted_amt) - QUIRE_BIAS) >> ES;

always@(*)begin
    if(kA < 0)begin  //-ve number 
        regA   = -kA;
        regSA  = 0;
        regime = 8'b0100_0000 >> regA;
    end
    else begin  //+ve number 
        regA = kA+1;
        regSA = 1;
        regime = 8'b0111_1111 - (8'b0111_1111 >> regA);
    end
end
//---------------exponent extraction ----------------------
always @(*) begin
    expA    = (shifted_amt >=0) ? (shifted_amt - QUIRE_BIAS) - (kA << ES)
                                    : ((-shifted_amt) - QUIRE_BIAS) - (kA << ES);   
end

//---------------sticky bit extraction---------------------
assign mask = ({Q_DIM{1'b1}} >> (FRAC_WIDTH + zero_count_w));

assign sticky_bit_flag = |(quire_acc_w & mask);


assign kA_e_o       = {{22{kA[9]}}, kA};
assign expA_e_o     = {{(32-N){1'b0}}, expA};
assign regime_e_o   = regime<<24;
assign frac64A_o    = frac64A_w;

endmodule
