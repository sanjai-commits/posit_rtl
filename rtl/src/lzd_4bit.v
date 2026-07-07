module lzd_4bit (
    input  [3:0] data_i,
    output [1:0] count_o,
    output       all_zero_o
);
    assign all_zero_o = (data_i == 4'b0000);
    
    // Optimized priority logic
    assign count_o[1] = ~data_i[3] & ~data_i[2];
    assign count_o[0] = ~data_i[3] & (data_i[2] | ~data_i[1]);
endmodule
