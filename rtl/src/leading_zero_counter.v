module leading_zero_counter #(
    parameter WIDTH = 512,
    parameter OUT_W = 9 // $clog2(512)
)(
    input  [WIDTH-1:0] data_i,
    output [OUT_W-1:0] count_o,
    output             all_zero_o
);
    // Base case for the counting of 0s
generate
    if (WIDTH == 4) begin : gen_base
        lzd_4bit base_cell (
            .data_i(data_i),
            .count_o(count_o),
            .all_zero_o(all_zero_o)
        );
    end 
    // Recursive Case
    else begin : gen_recursion
        wire [OUT_W-2:0] upper_count, lower_count;
        wire             upper_zero, lower_zero;

        // Instantiate Upper Half
        leading_zero_counter #(
            .WIDTH(WIDTH/2),
            .OUT_W(OUT_W-1)
        ) upper_half (
            .data_i(data_i[WIDTH-1 : WIDTH/2]),
            .count_o(upper_count),
            .all_zero_o(upper_zero)
        );

        // Instantiate Lower Half
        leading_zero_counter #(
            .WIDTH(WIDTH/2),
            .OUT_W(OUT_W-1)
        ) lower_half (
            .data_i(data_i[(WIDTH/2)-1 : 0]),
            .count_o(lower_count),
            .all_zero_o(lower_zero)
        );

        // Merge Logic
        assign all_zero_o = upper_zero & lower_zero;
        // Based on the upper zeros, logic goes if upper_zeros is 1, then 1xx(4 to 7), else 0xx(0 to 3) for 4bits
        assign count_o    = upper_zero ? {1'b1, lower_count} : {1'b0, upper_count};
    end
endgenerate
endmodule
