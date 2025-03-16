//synopsys translate_off
`include "/cad/synopsys/synthesis/2022.03/dw/sim_ver/DW_fp_sub.v"
`include "/cad/synopsys/synthesis/2022.03/dw/sim_ver/DW_fp_add.v"
`include "/cad/synopsys/synthesis/2022.03/dw/sim_ver/DW_fp_mult.v"
//synopsys translate_on

//evince /RAID2/EDA/synopsys/synthesis/cur/dw/doc/dwbb_overview.pdf & remember execute Xwin and setenv DISPLAY youp_IP:0

module NN(
	// Input signals
	clk,
	rst_n,
	in_valid_d,
	in_valid_t,
	in_valid_w1,
	in_valid_w2,
	data_point,
	target,
	weight1,
	weight2,
	// Output signals
	out_valid,
	out
);

parameter inst_sig_width = 23 ;
parameter inst_exp_width = 8 ;

input clk, rst_n, in_valid_d, in_valid_t, in_valid_w1, in_valid_w2 ;
input [inst_sig_width+inst_exp_width:0] target ;
input [inst_sig_width+inst_exp_width:0] data_point ;
input [inst_sig_width+inst_exp_width:0] weight1 ;
input [inst_sig_width+inst_exp_width:0] weight2 ;

output reg out_valid ;
output reg [inst_sig_width+inst_exp_width:0] out ;
//=========================================================================
integer i;
parameter lr = 32'h3a83126f;
parameter fp_1 = {1'b0,8'd127,23'd0};
//========================== FSM ==========================================
parameter idle = 4'd0 , input_data = 4'd1 , forward_lay1 =4'd2 , forward_lay2 = 4'd3 , backward_lay2 = 4'd4;
parameter backward_lay1 = 4'd5 , update_lay2 = 4'd6 , update_lay1 = 4'd7 , output_data = 4'd8;
reg [3:0] state,next_state;
reg debuf_signal;
//========================== 輸入信號暫存器 ================================
reg [3:0] counter,counter_buf1,counter_buf2;
reg [31:0] data_reg [3:0];
reg [31:0] w_lay1 [11:0]; // 0~3為layer1_channel1的weight , 4~7為layer1_channel2的weight , 8~11為layer1_channel3的weight
wire [31:0] w_lay1_ch1 [3:0];
wire [31:0] w_lay1_ch2 [3:0];
wire [31:0] w_lay1_ch3 [3:0];
reg [31:0] w_lay2 [2:0]; //layer2_channel1
reg [31:0] target_reg;
//========================== 乘法器的輸入、輸出 ============================
reg [31:0] mult_in_a [3:0];
reg [31:0] mult_in_b [3:0];
wire [31:0] mult_out [3:0];
reg [31:0] mult_out_buf [3:0];
//========================== 加法器的輸入、輸出 ============================
reg [31:0] add_in_a [2:0];
reg [31:0] add_in_b [2:0];
wire [31:0] add_out [2:0];
reg [31:0] add_out_buf [2:0];
//========================== 減法器的輸入、輸出 ============================
reg [31:0] sub_in_a;
reg [31:0] sub_in_b;
wire [31:0] sub_out;
//========================== node data ===================================
reg [31:0] h_lay1 [2:0];
reg [31:0] y_lay1 [2:0];
reg [31:0] y_lay2;
reg [31:0] delta_lay2;
reg [31:0] delta_lay1 [2:0];
wire [31:0] di_relu_h_lay1 [2:0]; // relu(h1)' di:differential

//========================== node data store =============================

always@(posedge clk or negedge rst_n)begin
    if (~rst_n) begin
        for(i=0;i<3;i=i+1)
            h_lay1[i] <= 32'd0;
    end
    else
        h_lay1[counter] <= (state == forward_lay1) ? add_out[2] : h_lay1[counter];
end

// always@(posedge clk or negedge rst_n)begin
//     if (~rst_n) begin
//         for(i=0;i<3;i=i+1)
//             y_lay1[i] <= 32'd0;
//     end
//     else
//         y_lay1[counter] <= (state == forward_lay1) ? ((add_out[2][31]) ? 32'd0 : add_out[2]) : y_lay1[counter];  //RELU
// end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n) begin
        for(i=0;i<3;i=i+1)
            y_lay1[i] <= 32'd0;
    end
    else begin
        if (state == forward_lay1) begin
            case (counter)
                4'd0: y_lay1[0] <= (add_out[2][31]) ? 32'd0 : add_out[2];  //RELU
                4'd1: y_lay1[1] <= (add_out[2][31]) ? 32'd0 : add_out[2];  //RELU
                4'd2: y_lay1[2] <= (add_out[2][31]) ? 32'd0 : add_out[2];  //RELU
                default: begin
                    for(i=0;i<3;i=i+1)
                        y_lay1[i] <= y_lay1[i];
                end
            endcase
        end
        else begin
            for(i=0;i<3;i=i+1)
                y_lay1[i] <= y_lay1[i];
        end
    end
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        y_lay2 <= 32'd0;
    else
        y_lay2 <= (state == forward_lay2) ? add_out[1] : y_lay2;
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        delta_lay2 <= 32'd0;
    else
        delta_lay2 <= (state == backward_lay2) ? sub_out : delta_lay2;
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n) begin
        for(i=0;i<3;i=i+1)
            delta_lay1[i] <= 32'd0;
    end
    else begin
        if (state == backward_lay1) 
            delta_lay1[counter] <= mult_out[1];
        else begin
            for(i=0;i<2;i=i+1)
                delta_lay1[i] <= delta_lay1[i];
        end
    end
end

assign di_relu_h_lay1[0] = (h_lay1[0][31]) ? 32'd0 : fp_1;
assign di_relu_h_lay1[1] = (h_lay1[1][31]) ? 32'd0 : fp_1;
assign di_relu_h_lay1[2] = (h_lay1[2][31]) ? 32'd0 : fp_1;

//============================================ FSM ============================================================
//============================================ state , next_state =============================================

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        state <= idle;
    else
        state <= next_state;
end

always@(*)begin
    case (state)
        idle: next_state = (in_valid_d | in_valid_w1) ? input_data : idle;
        input_data: next_state = (counter == 4'd4 && ~in_valid_d && ~in_valid_w1) ? forward_lay1 : input_data;
        forward_lay1: next_state = (counter_buf2 == 4'd2) ? forward_lay2 : forward_lay1;
        forward_lay2: next_state = (counter_buf2 == 4'd0) ? backward_lay2 : forward_lay2;
        backward_lay2: next_state = backward_lay1;
        backward_lay1: next_state = (counter_buf1 == 4'd2) ? update_lay2 : backward_lay1;
        update_lay2: next_state = (counter_buf1 == 4'd2 && counter_buf2 == 4'd2 && ~debuf_signal) ? update_lay1 : update_lay2;
        update_lay1: next_state = (counter_buf2 == 4'd11) ? output_data : update_lay1;
        output_data: next_state = idle;
        default: next_state = idle;
    endcase
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        debuf_signal <= 1'b0;
    else
        debuf_signal <= (state == backward_lay1 && next_state == update_lay2) ? 1'b1 : 1'b0;
end

//============================================ compute ========================================================

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        counter <= 4'd0;
    else begin
        case (next_state)
            idle: counter <= 4'd0;
            input_data: counter <= (in_valid_w1 | in_valid_d) ? counter + 4'd1 : 4'd0;
            forward_lay1: counter <= (state == input_data) ? 4'd0 : ((counter_buf2 == 4'd2) ? 4'd0 : ((counter_buf2 == counter) ? counter + 4'd1 : counter));
            forward_lay2: counter <= 4'd0;
            backward_lay2: counter <= 4'd1;
            backward_lay1: counter <= (state == backward_lay2) ? 4'd0 : ((counter_buf1 == 4'd2) ? 4'd0 : ((counter_buf1 == counter) ? counter + 4'd1 : counter));
            update_lay2: counter <= (state == backward_lay1) ? 4'd0 : ((counter_buf2 == 4'd2) ? 4'd0 : ((counter_buf2 == counter) ? counter + 4'd1 : counter));
            update_lay1: counter <= (state == update_lay2) ? 4'd0 : ((counter_buf2 == 4'd11) ? 4'd0 : ((counter_buf2 == counter) ? counter + 4'd1 : counter));
            output_data: counter <= 4'd0;
            default: counter <= 4'd0;
        endcase
    end
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        counter_buf1 <= 4'd0;
    else
        counter_buf1 <= counter;
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        counter_buf2 <= 4'd0;
    else
        counter_buf2 <= counter_buf1;
end

always@(*)begin
    case (state)
        idle: begin
            for(i=0;i<4;i=i+1)
                mult_in_a[i] = 32'd0;
        end
        input_data: begin
            for(i=0;i<4;i=i+1)
                mult_in_a[i] = 32'd0;
        end
        forward_lay1: begin
            for(i=0;i<4;i=i+1)
                mult_in_a[i] = data_reg[i];
        end
        forward_lay2: begin
            mult_in_a[0] = y_lay1[0];
            mult_in_a[1] = y_lay1[1];
            mult_in_a[2] = y_lay1[2];
            mult_in_a[3] = 32'd0;
        end
        backward_lay2: begin
            for(i=0;i<4;i=i+1)
                mult_in_a[i] = 32'd0;
        end
        backward_lay1: begin
            mult_in_a[0] = delta_lay2;
            mult_in_a[1] = mult_out_buf[0];
            mult_in_a[2] = 32'd0;
            mult_in_a[3] = 32'd0;        
        end
        update_lay2: begin
            mult_in_a[0] = lr;
            mult_in_a[1] = mult_out_buf[0];
            mult_in_a[2] = 32'd0;
            mult_in_a[3] = 32'd0;  
        end
        update_lay1: begin
            mult_in_a[0] = lr;
            mult_in_a[1] = mult_out_buf[0];
            mult_in_a[2] = 32'd0;
            mult_in_a[3] = 32'd0;  
        end
        output_data: begin
            for(i=0;i<4;i=i+1)
                mult_in_a[i] = 32'd0;
        end
        default: begin
            for(i=0;i<4;i=i+1)
                mult_in_a[i] = 32'd0;
        end
    endcase
end

always@(*)begin
    case (state)
        idle: begin
            for(i=0;i<4;i=i+1)
                mult_in_b[i] = 32'd0;
        end
        input_data: begin
            for(i=0;i<4;i=i+1)
                mult_in_b[i] = 32'd0;
        end
        forward_lay1: begin
            case (counter)
                4'd0: begin
                    for(i=0;i<4;i=i+1)
                        mult_in_b[i] = w_lay1_ch1[i];
                end
                4'd1: begin
                    for(i=0;i<4;i=i+1)
                        mult_in_b[i] = w_lay1_ch2[i];
                end
                4'd2: begin
                    for(i=0;i<4;i=i+1)
                        mult_in_b[i] = w_lay1_ch3[i];
                end
                default: begin
                    for(i=0;i<4;i=i+1)
                        mult_in_b[i] = 32'd0;
                end
            endcase
        end
        forward_lay2: begin
            mult_in_b[0] = w_lay2[0];
            mult_in_b[1] = w_lay2[1];
            mult_in_b[2] = w_lay2[2];
            mult_in_b[3] = 32'd0;
        end
        backward_lay2: begin
            for(i=0;i<4;i=i+1)
                mult_in_b[i] = 32'd0;
        end
        backward_lay1: begin
            mult_in_b[0] = w_lay2[counter];
            mult_in_b[1] = di_relu_h_lay1[counter];
            mult_in_b[2] = 32'd0;
            mult_in_b[3] = 32'd0;
        end
        update_lay2: begin
            mult_in_b[0] = delta_lay2;
            mult_in_b[1] = y_lay1[counter];
            mult_in_b[2] = 32'd0;
            mult_in_b[3] = 32'd0;
        end
        update_lay1: begin
            casez (counter)
                4'b00zz: begin
                    mult_in_b[0] = delta_lay1[0];
                    mult_in_b[1] = data_reg[counter[1:0]];
                    mult_in_b[2] = 32'd0;
                    mult_in_b[3] = 32'd0;
                end
                4'b01zz: begin
                    mult_in_b[0] = delta_lay1[1];
                    mult_in_b[1] = data_reg[counter[1:0]];
                    mult_in_b[2] = 32'd0;
                    mult_in_b[3] = 32'd0;
                end
                4'b10zz: begin
                    mult_in_b[0] = delta_lay1[2];
                    mult_in_b[1] = data_reg[counter[1:0]];
                    mult_in_b[2] = 32'd0;
                    mult_in_b[3] = 32'd0;
                end
                default: begin
                    for(i=0;i<4;i=i+1)
                        mult_in_b[i] = 32'd0;
                end
            endcase
        end
        output_data: begin
            for(i=0;i<4;i=i+1)
                mult_in_b[i] = 32'd0;
        end
        default: begin
            for(i=0;i<4;i=i+1)
                mult_in_b[i] = 32'd0;
        end
    endcase
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        for (i=0;i<4;i=i+1)
            mult_out_buf[i] <= 32'd0;
    end
    else begin
        for (i=0;i<4;i=i+1)
            mult_out_buf[i] <= mult_out[i];
    end
end

always@(*)begin
    case (state)
        idle: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
        input_data: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
        forward_lay1: begin
            add_in_a[0] = mult_out_buf[0];
            add_in_a[1] = mult_out_buf[2];
            add_in_a[2] = add_out_buf[0];
        end
        forward_lay2: begin
            add_in_a[0] = mult_out_buf[0];
            add_in_a[1] = mult_out_buf[2];
            add_in_a[2] = 32'd0;
        end
        backward_lay2: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
        backward_lay1: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
        update_lay2: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
        update_lay1: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
        output_data: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
        default: begin
            for(i=0;i<3;i=i+1)
                add_in_a[i] = 32'd0;
        end
    endcase
end

always@(*)begin
    case (state)
        idle: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
        input_data: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
        forward_lay1: begin
            add_in_b[0] = mult_out_buf[1];
            add_in_b[1] = mult_out_buf[3];
            add_in_b[2] = add_out_buf[1];
        end
        forward_lay2: begin
            add_in_b[0] = mult_out_buf[1];
            add_in_b[1] = add_out_buf[0];
            add_in_b[2] = 32'd0;
        end
        backward_lay2: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
        backward_lay1: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
        update_lay2: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
        update_lay1: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
        output_data: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
        default: begin
            for(i=0;i<3;i=i+1)
                add_in_b[i] = 32'd0;
        end
    endcase
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        for (i=0;i<3;i=i+1)
            add_out_buf[i] <= 32'd0;
    end
    else begin
        for (i=0;i<4;i=i+1)
            add_out_buf[i] <= add_out[i];
    end
end

always@(*)begin
    case (state)
        idle: sub_in_a = 32'd0;
        input_data: sub_in_a = 32'd0;
        forward_lay1: sub_in_a = 32'd0;
        forward_lay2: sub_in_a = 32'd0;
        backward_lay2: sub_in_a = y_lay2;
        backward_lay1: sub_in_a = 32'd0;
        update_lay2: sub_in_a = w_lay2[counter];
        update_lay1: sub_in_a = w_lay1[counter];
        output_data: sub_in_a = 32'd0;
        default: sub_in_a = 32'd0;
    endcase
end

always@(*)begin
    case (state)
        idle: sub_in_b = 32'd0;
        input_data: sub_in_b = 32'd0;
        forward_lay1: sub_in_b = 32'd0;
        forward_lay2: sub_in_b = 32'd0;
        backward_lay2: sub_in_b = target_reg;
        backward_lay1: sub_in_b = 32'd0;
        update_lay2: sub_in_b = mult_out_buf[1];
        update_lay1: sub_in_b = mult_out_buf[1];
        output_data: sub_in_b = 32'd0;
        default: sub_in_b = 32'd0;
    endcase
end

DW_fp_mult mult0(.a(mult_in_a[0]), .b(mult_in_b[0]), .rnd(3'd0), .z(mult_out[0]), .status(8'd0));
DW_fp_mult mult1(.a(mult_in_a[1]), .b(mult_in_b[1]), .rnd(3'd0), .z(mult_out[1]), .status(8'd0));
DW_fp_mult mult2(.a(mult_in_a[2]), .b(mult_in_b[2]), .rnd(3'd0), .z(mult_out[2]), .status(8'd0));
DW_fp_mult mult3(.a(mult_in_a[3]), .b(mult_in_b[3]), .rnd(3'd0), .z(mult_out[3]), .status(8'd0));

DW_fp_add add0(.a(add_in_a[0]), .b(add_in_b[0]), .rnd(3'd0), .z(add_out[0]), .status(8'd0));
DW_fp_add add1(.a(add_in_a[1]), .b(add_in_b[1]), .rnd(3'd0), .z(add_out[1]), .status(8'd0));
DW_fp_add add2(.a(add_in_a[2]), .b(add_in_b[2]), .rnd(3'd0), .z(add_out[2]), .status(8'd0));

DW_fp_sub sub0(.a(sub_in_a), .b(sub_in_b), .rnd(3'd0), .z(sub_out), .status(8'd0));

//==================== data_store ==================================
//==================== data_reg , w_lay1 ===========================
//==================== w_lay2 , target_reg =========================

always@(posedge clk or negedge rst_n)begin
    if (~rst_n) begin
        for (i=0;i<4;i=i+1)
            data_reg[i] <= 32'd0;
    end
    else begin
        if (in_valid_d)
            data_reg[counter] <= data_point;
        else begin
            for (i=0;i<4;i=i+1)
                data_reg[i] <= data_reg[i];
        end
    end
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        target_reg <= 32'd0;
    else
        target_reg <= (in_valid_t) ? target : target_reg;
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n) begin
        for (i=0;i<12;i=i+1)
            w_lay1[i] <= 32'd0;
    end
    else if (in_valid_w1)
        w_lay1[counter] <= weight1;
    else begin
        if (state == update_lay1 && counter == counter_buf1 && counter == counter_buf2)
                w_lay1[counter] <= sub_out;
        else begin
            for (i=0;i<12;i=i+1)
                w_lay1[i] <= w_lay1[i];
        end
    end
end

assign w_lay1_ch1[0] = w_lay1[0];
assign w_lay1_ch1[1] = w_lay1[1];
assign w_lay1_ch1[2] = w_lay1[2];
assign w_lay1_ch1[3] = w_lay1[3];
assign w_lay1_ch2[0] = w_lay1[4];
assign w_lay1_ch2[1] = w_lay1[5];
assign w_lay1_ch2[2] = w_lay1[6];
assign w_lay1_ch2[3] = w_lay1[7];
assign w_lay1_ch3[0] = w_lay1[8];
assign w_lay1_ch3[1] = w_lay1[9];
assign w_lay1_ch3[2] = w_lay1[10];
assign w_lay1_ch3[3] = w_lay1[11];

always@(posedge clk or negedge rst_n)begin
    if (~rst_n) begin
        for (i=0;i<3;i=i+1)
            w_lay2[i] <= 32'd0;
    end
    else if (in_valid_w2)
        w_lay2[counter] <= weight2;
    else begin
        if (state == update_lay2 && counter == counter_buf1 && counter == counter_buf2)
                w_lay2[counter] <= sub_out;
        else begin
            for (i=0;i<3;i=i+1)
                w_lay2[i] <= w_lay2[i];
        end
    end
end

//================================= output signal =========================================
//================================= out_valid , out =======================================

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        out_valid <= 1'b0;
    else
        out_valid <= (state == output_data) ? 1'b1 : 1'b0;
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        out <= 32'd0;
    else
        out <= (state == output_data) ? y_lay2 : 32'd0;
end

endmodule