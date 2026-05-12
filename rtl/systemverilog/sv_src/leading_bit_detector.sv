module leading_bit_detector #(
    parameter int IN_W  = 7,
    parameter int OUT_W = 3
)(
    input  logic [IN_W-1:0]  data_in_i,
    input  logic             leading_bit_i,
    output logic [OUT_W-1:0] run_count_o
);

    always_comb begin
        if (leading_bit_i) begin
            // Leading ONE detector
            unique casez (data_in_i)
                7'b1111111: run_count_o = 3'd7;
                7'b1111110: run_count_o = 3'd6;
                7'b111110?: run_count_o = 3'd5;
                7'b11110??: run_count_o = 3'd4;
                7'b1110???: run_count_o = 3'd3;
                7'b110????: run_count_o = 3'd2;
                7'b10?????: run_count_o = 3'd1;
                default:    run_count_o = 3'd1;
            endcase
        end
        else begin
            // Leading ZERO detector
            unique casez (data_in_i)
                7'b0000000: run_count_o = 3'd7;
                7'b0000001: run_count_o = 3'd6;
                7'b000001?: run_count_o = 3'd5;
                7'b00001??: run_count_o = 3'd4;
                7'b0001???: run_count_o = 3'd3;
                7'b001????: run_count_o = 3'd2;
                7'b01?????: run_count_o = 3'd1;
                default:    run_count_o = 3'd1;
            endcase
        end
    end

endmodule