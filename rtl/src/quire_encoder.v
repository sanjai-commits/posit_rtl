module quire_encoder#(
    parameter N          = 8,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 64,
    parameter Q_DIM      = 16*N
)(
    input                       clk,
    input                       rst_n,
    input signed [Q_DIM-1:0]    quire_acc_i,
    input                       quire_nar_i,
    
    output       [N-1:0]        posit_val_o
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

wire signed [9:0]              shifted_amt;
wire signed [9:0]              kA;       
reg [N-1:0]                    expA;

reg [9:0]                      regA;
reg                            regSA;

reg [7:0]                      regime;     //both sign and regime binded 6 or 7 bits

//-----sticky and guard bit wire/reg declaration----------
reg [N-1:0]                   posit_temp;
reg [N-1:0]                   expA_8;
reg [7:0]                     fracA_8;

reg                           bitNPlusOne;
reg                           bitsMore;
reg                           increment;
reg signed [5:0]              frac_shift;
reg [2:0]                     fracA;
reg [N-1:0]                   expA_used;
reg signed [1:0]              expA_shift;
reg signed [5:0]              frac_keep_bits;
reg [FRAC_WIDTH-1:0]          sticky_bit_mask;

//----------------Pipeline varibales--------------------------
reg  [$clog2(Q_DIM_ORG)-1 : 0] zeros_q;
reg                            all_zero_q;
reg [Q_DIM-1:0]                quire_acc_q;
reg                            sign_bit_q;
reg                            quire_nar_q;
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

always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            zeros_q     <= 0;
            all_zero_q  <= 0;
            quire_acc_q <= 0;
            sign_bit_q  <= 0;
            quire_nar_q <= 0;
        end
        else begin
            zeros_q     <= zeros_w;
            all_zero_q  <= all_zero_w;
            quire_acc_q <= quire_acc_w;
            sign_bit_q  <= sign_bit_w;
            quire_nar_q <= quire_nar_i;
        end
end

assign zero_count_w    = all_zero_q ? Q_DIM : (zeros_q -(Q_DIM_ORG - Q_DIM));
assign quire_zero_flag = all_zero_q;

//----------------frac extraction--------------------------
assign normalized_w = quire_acc_q << zero_count_w;

assign frac64A_w = normalized_w[(Q_DIM-2) -: FRAC_WIDTH];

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

assign sticky_bit_flag = |(quire_acc_q & mask);

always@(*)begin
    //default values
        posit_temp  = 0;
        expA_8      = 0;
        fracA_8     = 0;
        bitNPlusOne = 0;
        bitsMore    = 0;
        frac_shift  = 0;
        fracA       = 0;
        expA_used   = 0;
        increment   = 0;
        expA_shift  = 0;
        frac_keep_bits = 0;
        sticky_bit_mask= 0;

    if (quire_nar_q) begin
       posit_temp = 8'h80;
    end
    else if(quire_zero_flag)begin
        posit_temp = 8'h00;
    end
    else if(regA > 6)begin //maxpos and minpos 7,8... 
        posit_temp = regSA ? 8'b01111111 : 8'b00000001;
    end
    else begin //0,1,2,3,4,5,6
        //removing hidden bit 0,xxxx
        // frac64_w        = frac64A_w & {1'b0, {(FRAC_WIDTH-1){1'b1}}};
        frac_keep_bits  = N - regA - ES - 2;//frac bits will be used for Posit
        expA_shift      = N - regA - 4;
        frac_shift      = (FRAC_WIDTH-1) - frac_keep_bits; 

        if(regA <= (N-4))begin //have fraction bits frac_keep_bits >= 0, regA 0,1,2,3,4
            fracA           = (frac64A_w >> frac_shift) & ((1<<(N-5))-1);
            bitNPlusOne     = (frac_keep_bits > 0) ? 
                                frac64A_w[FRAC_WIDTH - frac_keep_bits - 2] : 
                                frac64A_w[FRAC_WIDTH - 2];
            sticky_bit_mask = (64'd1 << (FRAC_WIDTH - frac_keep_bits - 2))-1;
            bitsMore        = |(frac64A_w & sticky_bit_mask) ;
            expA_8          = expA << expA_shift;
            fracA_8         = {5'd0, fracA};
        end
        else begin 
            //No exponent
            if(regA == (N-2))begin //regA 6
                bitNPlusOne = expA[1];//(expA & 8'd2);
                bitsMore    = expA[0];
                expA_8      = 0;
            end
            //One exponet
            else if (regA == (N-3)) begin //regA 5
                bitNPlusOne = expA[0];
                expA_8   = expA[1];
            end

            bitsMore = (frac64A_w>0) ? 1'b1 : bitsMore;
        end
        //Packing 8 bit posit
        posit_temp = regime | expA_8 | fracA_8;

        //Using of guard and sticky bits for rounding 
        increment = bitNPlusOne && (posit_temp[0] || bitsMore);
        posit_temp = posit_temp + increment;
    end
end

//--------------------Posit representation-----------------------------
assign posit_val_o = sign_bit_q ? -posit_temp
                                :  posit_temp;

endmodule
