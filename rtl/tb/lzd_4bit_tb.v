module lzd_4bit_tb;

//---------wire/reg declaration-----------------------
reg    [3:0] data_i;
wire     [1:0] count_o;
wire           all_zero_o;

//--------module instantiation------------------------
lzd_4bit lzd_4bit_i(
    .data_i(data_i),
    .count_o(count_o),
    .all_zero_o(all_zero_o)
);

//-------testcases-------------------------------------
initial begin
    #10;
    data_i = 4'b0010;
    #10;data_i = 4'b0001;
    #10;data_i = 4'b0100;
    #10;data_i = 4'b0000;
    #10;data_i = 4'b1111;
    #10;

    $display("The output for input %b is count %d, is all zero %b",data_i, count_o, all_zero_o);
    $finish;
end


endmodule