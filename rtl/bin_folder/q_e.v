/*module quire_encoder#(
    parameter N          = 8,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 8,
    parameter Q_DIM      = 16*N
)(
    input  signed [Q_DIM-1:0]          quire_acc_i, //ex 128 bits
    input                              quire_nar_i,

    // output      [N-1:0]              posit_val_o
    output          signed [9:0]        kA_e_o, 
    output          [N-1:0]             expA_e_o, 
    output          [31:0]              regime_e_o,
    output          [63:0]              frac64A_o
);


//------------------local parameters---------------------------------
localparam QUIRE_BIAS  = (8*N) - 16; 
localparam Q_INDEX     = Q_DIM-1;

//------------------reg/wire declaration----------------------------
wire                           sign_bit_w;
wire [Q_DIM-1:0]               quire_acc_w;

wire                           all_zero_w;
wire [$clog2(Q_DIM)-1 : 0]     zeros_w;
wire [$clog2(Q_DIM+1)-1 : 0]   zero_count_w;

wire [FRAC_WIDTH-1:0]          frac64A_w;
wire [Q_DIM-1:0]               mask;
wire                           sticky_bit_flag;

wire signed [9:0]             shifted_amt;
wire signed [9:0]             kA;            
wire [N-1:0]                  expA;
wire signed [10:0]            scale_val;

reg [9:0]                     regA;
reg                           regSA;

reg [7:0]                     regime;

//-----------------Posit variables----------------------------------
reg [N-1:0]                   posit_temp;
reg [N-1:0]                   expA_8;
reg [7:0]                     fracA_8;

reg                           bitNPlusOne;
reg                           bitsMore;
reg signed [5:0]              frac_shift;
reg [2:0]                     fracA;
reg [N-1:0]                   expA_used;
reg                           increment;   
reg [FRAC_WIDTH-1:0]          frac64_w;//[N-6:0]   
reg signed [1:0]              expA_shift;
reg signed [5:0]              frac_keep_bits;
reg [FRAC_WIDTH-1:0]          sticky_bit_mask;

//------------------sign bit-----------------------------------------
assign sign_bit_w = quire_acc_i[Q_DIM-1];

assign quire_acc_w = sign_bit_w ? (-quire_acc_i) : quire_acc_i;

//--------------------frac bits--------------------------------------
leading_zero_counter #(
    .WIDTH(Q_DIM),
    .OUT_W( $clog2(Q_DIM))
)leading_zero_counter_i(
        .data_i(quire_acc_w),
        .count_o(zeros_w),
        .all_zero_o(all_zero_w)
);

//counting leading zeros in quire acc
assign zero_count_w    = all_zero_w ? Q_DIM : zeros_w;
assign quire_zero_flag = all_zero_w;

assign frac64A_w        = quire_acc_w[Q_INDEX - zero_count_w -: FRAC_WIDTH];
// assign frac64A_w       = quire_acc_w >>> (Q_DIM - FRAC_WIDTH - zero_count_w);

//--------------------Sticky bit detection----------------------------
assign mask            = ({Q_DIM{1'b1}} >> (FRAC_WIDTH + zero_count_w));

assign sticky_bit_flag = |(quire_acc_w & mask);

//---------------------scale components-------------------------------
assign shifted_amt = ((16*N)-1) - zero_count_w;//((Q_DIM)-1) - zero_count_w; //make it vailid for variables also

assign scale_val  = $signed(shifted_amt) - QUIRE_BIAS;

assign kA         =  $signed(scale_val) >>> ES;

assign expA       =  $signed(scale_val) - (kA <<< ES);

//--------------------Regime construction-----------------------------------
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


assign kA_e_o = kA;
assign expA_e_o = expA;
assign regime_e_o = regime << 24;
assign frac64A_o = {frac64A_w, 56'd0};

// always@(*)begin
//     //default values
//         posit_temp  = 0;
//         expA_8      = 0;
//         fracA_8     = 0;
//         bitNPlusOne = 0;
//         bitsMore    = 0;
//         frac_shift  = 0;
//         fracA       = 0;
//         expA_used   = 0;
//         increment   = 0;
//         frac64_w    = 0;
//         expA_shift  = 0;
//         frac_keep_bits = 0;
//         sticky_bit_mask= 0;

//     if (quire_nar_i) begin
//        posit_temp = 8'h80;
//     end
//     else if(quire_zero_flag)begin
//         posit_temp = 8'h00;
//     end
//     else if(regA > 6)begin //maxpos and minpos 7,8... 
//         posit_temp = regSA ? 8'b01111111 : 8'b00000001;
//     end
//     else begin //0,1,2,3,4,5,6
//         //removing hidden bit 0,xxxx
//         frac64_w        = frac64A_w & {1'b0, {(FRAC_WIDTH-1){1'b1}}};
//         frac_keep_bits  = N - regA - ES - 2;//Number of frac bits will be used for Posit
//         expA_shift      = N - regA - 4;
//         frac_shift      = (FRAC_WIDTH-1) - frac_keep_bits; 

//         if(regA <= (N-4))begin //have fraction bits frac_keep_bits >= 0, regA 0,1,2,3,4
//             //extraction of frac bits
//             fracA           = (frac64_w >> frac_shift) & ((1<<(N-5))-1);

//             bitNPlusOne     = (frac_keep_bits > 0) ? 
//                                 frac64_w[FRAC_WIDTH - frac_keep_bits - 2] : 
//                                 frac64_w[FRAC_WIDTH - 2];

//             //detection of sticky bits
//             sticky_bit_mask = (8'd1 << (FRAC_WIDTH - frac_keep_bits - 2)) - 1;
//             bitsMore        = |(frac64_w & sticky_bit_mask);
//             expA_8          = expA << expA_shift;
//             fracA_8         = {5'd0, fracA};
//         end
//         else begin
//             if(regA == (N-2))begin //regA 6
//                 bitNPlusOne = expA[1];//(expA & 8'd2);
//                 bitsMore    = expA[0];
//                 expA_8      = 0;
//             end
//             //One exponet
//             else if (regA == (N-3)) begin //regA 5
//                 bitNPlusOne = expA[0];
//                 expA_8   = expA[1];
//             end

//             bitsMore = (frac64_w>0) ? 1'b1 : bitsMore;
//         end

//         //Packing 8 bit posit
//         posit_temp = regime | expA_8 | fracA_8;

//         //Using of guard and sticky bits for rounding 
//         increment = bitNPlusOne && (posit_temp[0] || bitsMore);
//         posit_temp = posit_temp + increment;
//     end
// end

// //--------------------Posit representation-----------------------------
// assign posit_val_o = sign_bit_w ? -posit_temp
//                                 :  posit_temp;
endmodule*/

module quire_encoder#(
    parameter N          = 8,
    parameter N_CRT      = 32,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 64,
    parameter Q_DIM      = 16*N_CRT
)(
    input  signed [127:0]              quire_acc_i, 
    input                              quire_nar_i,

    // output      [N-1:0]              posit_val_o
    output          signed [9:0]        kA_e_o, 
    output          [N-1:0]             expA_e_o, 
    output          [31:0]              regime_e_o,
    output          [63:0]              frac64A_o
);

localparam QUIRE_BIAS  = (8*N_CRT) - 16; //why 16?

//--------------wire/Reg declartion-------------------------
wire                           sign_bit_w;
wire                           all_zero_w;
wire [$clog2(Q_DIM)-1 : 0]     zeros_w;
wire [$clog2(Q_DIM)-1 : 0]     zero_count_w;
wire [3:0]                     regime_bits_w;
wire [ES-1:0]                  exponent_bits_w;
wire [FRAC_WIDTH-1:0]          frac64A_w;//[N-6:0]   
reg [FRAC_WIDTH-1:0]           frac64_w;//[N-6:0]   

wire signed [Q_DIM-1:0]        quire_acc_w;
wire [Q_DIM-1:0]               mask;
wire                           quire_zero_flag;

reg                            non_zero_flag;
wire                           sticky_bit_flag;

reg                            bitNPlusOne;
reg                            bitsMore;

//----------------Posit variables---------------------------
wire signed [9:0]             shifted_amt;
wire signed [9:0]             kA;        //size should be adjusted latter
reg [N-1:0]                   expA;
reg [N-1:0]                   expA_8;
reg [N-1:0]                   expA_used;
reg [9:0]                     regA;
reg                           regSA;

reg [7:0]                     regime;     //both sign and regime binded 6 or 7 bits
reg [2:0]                     fracA;
reg [7:0]                     fracA_8;
reg [FRAC_WIDTH-1:0]                    sticky_bit_mask;
reg signed [5:0]              frac_keep_bits;
reg signed [5:0]              frac_shift;

reg signed [1:0]              expA_shift;
reg [N-1:0]                   posit_temp;
reg                           increment;   

wire [511:0]                  quire_acc_i_ext;

//---------------------sign bit-----------------------------
assign sign_bit_w = quire_acc_i[127];

assign quire_acc_i_ext =  {{192{quire_acc_i[127]}}, quire_acc_i, 192'd0};

assign quire_acc_w = sign_bit_w ? (-quire_acc_i_ext) : quire_acc_i_ext;

//--------------------frac bits----------------------------
leading_zero_counter #(
    .WIDTH(Q_DIM),
    .OUT_W( $clog2(Q_DIM))
)leading_zero_counter_i(
        .data_i(quire_acc_w),
        .count_o(zeros_w),
        .all_zero_o(all_zero_w)
);

assign zero_count_w    = all_zero_w ? Q_DIM : zeros_w;
assign quire_zero_flag = all_zero_w;
assign frac64A_w       = quire_acc_w >>> (Q_DIM - FRAC_WIDTH - zero_count_w);// >>> or >>

//--------------------sticky bits detection----------------------------
//the mask shoulde be 1,FFFFFFFF which 11 bits shifted and remaining bits
assign mask = ({Q_DIM{1'b1}} >> (FRAC_WIDTH + zero_count_w));

assign sticky_bit_flag = |(quire_acc_w & mask);

//--------------------Regime bit(kA)--------------------------------------
assign shifted_amt = ((16*N_CRT)-1) - zero_count_w;

//for shift_amt positive value 
// assign kA          =  (shifted_amt >=0) ? (shifted_amt - QUIRE_BIAS) >>> 2 
//                                         : ((-shifted_amt) - QUIRE_BIAS) >>> 2;
assign kA          =  (shifted_amt >=0) ? (shifted_amt - QUIRE_BIAS) >> 2 
                                        : ((-shifted_amt) - QUIRE_BIAS) >> 2;

//--------------------Exponent bit-----------------------------------------
always @(*) begin
    expA    = (shifted_amt >=0) ? (shifted_amt - QUIRE_BIAS) - (kA << 2)
                                    : ((-shifted_amt) - QUIRE_BIAS) - (kA << 2);   
end

//--------------------Regime construction-----------------------------------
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
end//verified


assign kA_e_o = kA;
assign expA_e_o = expA;
assign regime_e_o = regime << 24;
assign frac64A_o = frac64A_w;


// always@(*)begin
//     //default values
//         posit_temp  = 0;
//         expA_8      = 0;
//         fracA_8     = 0;
//         bitNPlusOne = 0;
//         bitsMore    = 0;
//         frac_shift  = 0;
//         fracA       = 0;
//         expA_used   = 0;
//         increment   = 0;
//         frac64_w    = 0;
//         expA_shift  = 0;
//         frac_keep_bits = 0;
//         sticky_bit_mask= 0;

//     if (quire_nar_i) begin
//        posit_temp = 8'h80;
//     end
//     else if(quire_zero_flag)begin
//         posit_temp = 8'h00;
//     end
//     else if(regA > 6)begin //maxpos and minpos 7,8... 
//         posit_temp = regSA ? 8'b01111111 : 8'b00000001;
//     end
//     else begin //0,1,2,3,4,5,6
//         //removing hidden bit 0,xxxx
//         frac64_w        = frac64A_w & {1'b0, {(FRAC_WIDTH-1){1'b1}}};
//         frac_keep_bits  = N - regA - ES - 2;//frac bits will be used for Posit
//         expA_shift      = N - regA - 4;
//         frac_shift      = (FRAC_WIDTH-1) - frac_keep_bits; 

//         if(regA <= (N-4))begin //have fraction bits frac_keep_bits >= 0, regA 0,1,2,3,4
//             fracA           = (frac64_w >> frac_shift) & ((1<<(N-5))-1);
//             bitNPlusOne     = (frac_keep_bits > 0) ? 
//                                 frac64_w[FRAC_WIDTH - frac_keep_bits - 2] : 
//                                 frac64_w[FRAC_WIDTH - 2];
//             sticky_bit_mask = (64'd1 << (FRAC_WIDTH - frac_keep_bits - 2))-1;
//             bitsMore        = |(frac64_w & sticky_bit_mask) ;
//             expA_8          = expA << expA_shift;
//             fracA_8         = {5'd0, fracA};
//         end
//         else begin 
//             //No exponent
//             if(regA == (N-2))begin //regA 6
//                 bitNPlusOne = expA[1];//(expA & 8'd2);
//                 bitsMore    = expA[0];
//                 expA_8      = 0;
//             end
//             //One exponet
//             else if (regA == (N-3)) begin //regA 5
//                 bitNPlusOne = expA[0];
//                 expA_8   = expA[1];
//             end

//             bitsMore = (frac64_w>0) ? 1'b1 : bitsMore;
//         end
//         //Packing 8 bit posit
//         posit_temp = regime | expA_8 | fracA_8;

//         //Using of guard and sticky bits for rounding 
//         increment = bitNPlusOne && (posit_temp[0] || bitsMore);
//         posit_temp = posit_temp + increment;
//     end
// end

// //--------------------Posit representation-----------------------------
// assign posit_val_o = sign_bit_w ? -posit_temp
//                                 :  posit_temp;

endmodule 

