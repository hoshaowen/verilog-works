`include "/home/lab911_1/Desktop/7113064485/Iclab_2021_Fall/ICLAB_07/synchronizer.v"
`include "/home/lab911_1/Desktop/7113064485/Iclab_2021_Fall/ICLAB_07/syn_XOR.v"
`include "/home/lab911_1/Desktop/7113064485/Iclab_2021_Fall/ICLAB_07/DESIGN MODULE.v"

module CDC( clk_1, clk_2, clk_3, in_valid, rst_n, message, mode, CRC, out_valid, out);
input clk_1;
input clk_2;
input clk_3;
input rst_n;
input in_valid;
input[59:0]message;
input CRC;
input mode;
output out_valid;
output [59:0]out;

//=======================module1=======================
wire [59:0] module1_out;
wire module1_crc_out,module1_mode_out,module1_ok;

//=======================module2=======================
wire in_valid2;
wire [59:0] module2_result;
wire module2_finish;

//=======================module3=======================
wire in_valid3;

CLK_1_MODULE clk1( .clk(clk_1), .in_valid(in_valid), .rst_n(rst_n), .message(message), .mode(mode), .CRC(CRC),
                .message_out(module1_out), .CRC_out(module1_crc_out), .mode_out(module1_mode_out), .ok(module1_ok));

syn_XOR clk1_clk2(.IN(module1_ok), .OUT(in_valid2), .TX_CLK(clk_1), .RX_CLK(clk_2), .RST_N(rst_n));

CLK_2_MODULE clk2( .clk(clk_2), .in_valid(in_valid2), .rst_n(rst_n), .message(module1_out), 
                .mode(module1_mode_out), .CRC(module1_crc_out), .out(module2_result), .finish(module2_finish));

syn_XOR clk2_clk3(.IN(module2_finish), .OUT(in_valid3), .TX_CLK(clk_2), .RX_CLK(clk_3), .RST_N(rst_n));

CLK_3_MODULE clk3( .clk(clk_3), .in_valid(in_valid3), .rst_n(rst_n), 
                .result(module2_result), .out_valid(out_valid), .out(out));

endmodule
