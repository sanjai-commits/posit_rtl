`timescale 1ns/1ps
`include "POSIT_CONSTANT.svh"
`include "leading_bit_detector.sv"

module posit_decoder #(
    parameter int N  = 8,
    parameter int ES = 2
)(
    input  logic [N-1:0] posit_val_i,
    output logic         sign_bit_o,
    output logic signed [5:0] scale_val_o,
    output logic [N-5:0] mantissa_o
);

    // ---------- Internal signals -----------------
    logic [N-1:0] posit_mag;
    logic         regime_bit;
    logic [2:0]   run_count;

    logic signed [3:0] k;
    logic signed [5:0] range;

    logic [3:0] count;
    logic [3:0] count_rem;

    logic [ES-1:0] exponent;
    logic [ES-1:0] exponent_raw;

    logic [2:0] fract_index;
    logic signed [3:0] fract_index_raw;
    logic [N-1:0] fract_mask;

    logic [N-6:0] fract_bits;
    logic [N-6:0] shifted_fract_bits;
    logic [1:0] shift_amt;

    // ---------- sign bit -------------------------
    assign sign_bit_o = posit_val_i[N-1];

    // ---------- magnitude (2's complement if negative) ----------
    assign posit_mag = sign_bit_o ? (~posit_val_i + 1'b1) : posit_val_i;

    // ---------- regime ---------------------------
    assign regime_bit = posit_mag[N-2];

    leading_bit_detector inst_1 (
        .data_in_i(posit_mag[N-2:0]),
        .leading_bit_i(regime_bit),
        .run_count_o(run_count)
    );

    always_comb begin
        if (regime_bit)
            k = run_count - 1;
        else
            k = -run_count;
    end

    assign count = (run_count != (N-1)) ? (N - 2 - run_count) : 0;

    // ---------- range ----------------------------
    assign range = k <<< ES;

    // ---------- exponent -------------------------
    always_comb begin
        count_rem = count;

        if (count_rem >= ES) begin
            exponent = (posit_mag >> (N-3-run_count-ES+1)) & ((1 << ES) - 1);
            count_rem -= ES;
        end
        else if (count_rem > 0 && count_rem < ES) begin
            exponent_raw = (posit_mag >> (N-3-run_count-count_rem+1)) 
                           & ((1 << count_rem) - 1);
            exponent = exponent_raw << (ES - count_rem);
            count_rem = 0;
        end
        else begin
            exponent = '0;
            count_rem = 0;
        end
    end

    assign scale_val_o = range + exponent;

    // ---------- fraction -------------------------
    assign fract_index_raw = N - 3 - run_count - ES;
    assign fract_index     = (fract_index_raw < 0) ? 3'd0 : fract_index_raw;
    assign fract_mask      = (1 << (fract_index + 1)) - 1;

    always_comb begin
        if (fract_index_raw < 0)
            fract_bits = '0;
        else
            fract_bits = posit_mag & fract_mask;
    end

    always_comb begin
        if (fract_index_raw < 0)
            shift_amt = 0;
        else if (fract_index >= 3)
            shift_amt = 0;
        else
            shift_amt = 3 - (fract_index + 1);

        shifted_fract_bits = fract_bits << shift_amt;
        mantissa_o = {1'b1, shifted_fract_bits};
    end

endmodule