module posit_mac_quire #(
    parameter N          = 8,
    parameter ES         = 2,
    parameter MANT_WIDTH = 4,
    parameter FRAC_WIDTH = 8,
    parameter Q_DIM      = 107
)(
    input              clk,
    input              rst_n,
    input  [N-1:0]     posit_valA_i,
    input  [N-1:0]     posit_valB_i,

    output reg [N-1:0] posit_val_o
);

    //---------------- Input Registers ----------------
    reg [N-1:0] posit_valA_r;
    reg [N-1:0] posit_valB_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            posit_valA_r <= 8'd0;
            posit_valB_r <= 8'd0;
        end
        else begin
            posit_valA_r <= posit_valA_i;
            posit_valB_r <= posit_valB_i;
        end
    end

    //---------------- Core ----------------
    wire  [N-1:0] posit_val_w;

    posit_mac_quire_core #(
        .N(N),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH),
        .Q_DIM(Q_DIM)
    ) u_core (
        .clk(clk),
        .rst_n(rst_n),
        .posit_valA_i(posit_valA_r),
        .posit_valB_i(posit_valB_r),
        .posit_val_o(posit_val_w)
    );

    //---------------- Output Register ----------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            posit_val_o <= 8'd0;
        end
        else begin
            posit_val_o <= posit_val_w;
        end
    end

endmodule
