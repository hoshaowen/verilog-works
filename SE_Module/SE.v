`include "sram64x64b.v"
`include "sram16x40b.v"
`include "sram8x29b.v"
`include "asyn_fifo.v" //裡面有包含synchronizer的module

module  SE(
//inputs
input clk1,
input clk2,
input clk3,
input reset,
input ready,
input [63:0] idata,
input [39:0] w_data,
//outputs
output reg busy1,
output reg busy2,
output reg busy3,
output reg [5:0] iaddr,
output reg [3:0] w_addr,
output reg input_crd,
output reg weight_crd,
output reg OUTPUT_cwr,
output reg [28:0] OUTPUT_data_wr,
output reg [2:0] OUTPUT_addr_wr);

integer i;

//layer0(clk1)===================================================================================
reg [13:0] accu [7:0]; //accumulatior
reg [63:0] idata_reg;
reg flag0;
reg [1:0] ct0;
reg lay0_finish;

always@(posedge clk1 or posedge reset) begin
    if (reset)
        busy1 <= 1'b0;
    else if (ready)
        busy1 <= 1'b1;
    else if (ct0 == 2'd2)
        busy1 <= 1'b0;
end  

always@(posedge clk1 or posedge reset)begin
    if(reset) begin
        input_crd <= 1'b0;
        idata_reg <= 64'd0;
        iaddr <= 6'd0;
        flag0 <= 1'b0;
        ct0 <= 2'd0;
        lay0_finish <= 1'b0;

        for(i=0;i<8;i=i+1)
            accu[i] <= 14'd0;
    end
    else begin
        input_crd <= 1'b1;
        flag0 <= input_crd;
        idata_reg <= (flag0) ? idata : idata_reg;
        lay0_finish <= (ct0 == 2'd2 && busy1 == 1'b0) ? 1'b1 : lay0_finish;

        if(iaddr == 6'd63)
            ct0 <= (ct0 == 2'd2) ? ct0 : ct0 + 2'd1; 

        if(input_crd)
            iaddr <= (iaddr == 6'd63) ? iaddr : iaddr + 6'd1;

        if(busy1) begin
            accu[0] <= accu[0] + idata_reg[7:0];
            accu[1] <= accu[1] + idata_reg[15:8];
            accu[2] <= accu[2] + idata_reg[23:16];
            accu[3] <= accu[3] + idata_reg[31:24];
            accu[4] <= accu[4] + idata_reg[39:32];
            accu[5] <= accu[5] + idata_reg[47:40];
            accu[6] <= accu[6] + idata_reg[55:48];
            accu[7] <= accu[7] + idata_reg[63:56];
        end
    end
end

//layer1(clk2)===================================================================================
wire ok0;
reg [13:0] acc_rec [7:0]; // accumulatior receiver
reg [39:0] wdata_reg;
reg flag1;
reg flag2;
reg [2:0] ct1;
reg [21:0] lay1_out [7:0];
reg [21:0] mul1 [7:0];
reg [4:0] mul2 [7:0];
reg [25:0] mul_out [7:0];
reg [28:0] add1 [6:0];
reg [28:0] add2 [6:0];
reg [28:0] add_out [6:0];
reg [25:0] pipe0 [7:0];
reg [28:0] pipe1 [3:0];
reg [28:0] pipe2 [1:0];
reg [28:0] pipe3;
reg wen;
wire full;

always@(posedge clk2 or posedge reset) begin
    if (reset)
        busy2 <= 1'b0;
    else if (ready)
        busy2 <= 1'b1;
    else if (&w_addr && &ct1)
        busy2 <= 1'b0;
end 

synchronizer yn1(.D(lay0_finish), .Q(ok0), .clk(clk2), .reset(reset));

always@(posedge clk2 or posedge reset)begin
    if(reset) begin
        weight_crd <= 1'b0;
        wdata_reg <= 40'd0;
        w_addr <= 4'd0;
        flag1 <= 1'b0;
        flag2 <= 1'b0;
        ct1 <= 3'd0;
        wen <= 1'b0;

        for(i=0;i<8;i=i+1)
            acc_rec[i] <= 14'd0;
        for(i=0;i<8;i=i+1)
            lay1_out[i] <= 22'd0;
    end
    else if(full & wen)
    begin end
    else if (ok0) begin
        weight_crd <= 1'b1;
        flag1 <= weight_crd;
        flag2 <= (ct1 == 3'd7) ? 1'b1 : flag2;
        wdata_reg <= (flag1) ? w_data : wdata_reg;
        ct1 <= (w_addr[2:0] > 4'd5) ? ct1 + 3'd1 : 3'd0;

        if(w_addr == 4'd13)
            wen <= 1'b1;
        else if(&ct1)
            wen <= 1'b0;
        
        for(i=0;i<8;i=i+1)
            acc_rec[i] <= accu[i];

        if(~pipe3[28] && ~flag2)
            lay1_out[ct1] <= pipe3[21:0];
        
        if(weight_crd)begin
            if(w_addr[3])
                w_addr <= (&w_addr) ? w_addr : w_addr + 4'd1;
            else if(w_addr == 4'd7)
                w_addr <= flag2 ? w_addr + 4'd1 : w_addr;
            else
                w_addr <= w_addr + 4'd1;
        end
    end
end

always@(posedge clk2 or posedge reset)begin
    if(reset) begin
        for(i=0;i<8;i=i+1)
            pipe0[i] <= 26'd0;
        for(i=0;i<4;i=i+1)
            pipe1[i] <= 29'd0;

        pipe2[0] <= 29'd0;
        pipe2[1] <= 29'd0;
        pipe3 <= 29'd0;
    end
    else if(full)
    begin end
    else begin
        for(i=0;i<8;i=i+1)
            pipe0[i] <= mul_out[i];
        for(i=0;i<4;i=i+1)
            pipe1[i] <= add_out[i];

        pipe2[0] <= add_out[4];
        pipe2[1] <= add_out[5];
        pipe3 <= add_out[6];
    end
end

always@(*)begin
    //乘法器輸入===========================
    if(flag2)begin
        mul1[0] = lay1_out[0];
        mul1[1] = lay1_out[1];
        mul1[2] = lay1_out[2];
        mul1[3] = lay1_out[3];
        mul1[4] = lay1_out[4];
        mul1[5] = lay1_out[5];
        mul1[6] = lay1_out[6];
        mul1[7] = lay1_out[7];
    end
    else begin
        mul1[0] = {8'd0,acc_rec[0]};
        mul1[1] = {8'd0,acc_rec[1]};
        mul1[2] = {8'd0,acc_rec[2]};
        mul1[3] = {8'd0,acc_rec[3]};
        mul1[4] = {8'd0,acc_rec[4]};
        mul1[5] = {8'd0,acc_rec[5]};
        mul1[6] = {8'd0,acc_rec[6]};
        mul1[7] = {8'd0,acc_rec[7]};
    end
    mul2[0] = wdata_reg[4:0];
    mul2[1] = wdata_reg[9:5]; 
    mul2[2] = wdata_reg[14:10]; 
    mul2[3] = wdata_reg[19:15]; 
    mul2[4] = wdata_reg[24:20]; 
    mul2[5] = wdata_reg[29:25]; 
    mul2[6] = wdata_reg[34:30]; 
    mul2[7] = wdata_reg[39:35];

    //加法器輸入==========================
    add1[0] = {pipe0[0][25],3'd0,pipe0[0][24:0]};
    add1[1] = {pipe0[2][25],3'd0,pipe0[2][24:0]};
    add1[2] = {pipe0[4][25],3'd0,pipe0[4][24:0]};
    add1[3] = {pipe0[6][25],3'd0,pipe0[6][24:0]};
    add1[4] = pipe1[0];
    add1[5] = pipe1[2];
    add1[6] = pipe2[0];
    add2[0] = {pipe0[1][25],3'd0,pipe0[1][24:0]};
    add2[1] = {pipe0[3][25],3'd0,pipe0[3][24:0]};
    add2[2] = {pipe0[5][25],3'd0,pipe0[5][24:0]};
    add2[3] = {pipe0[7][25],3'd0,pipe0[7][24:0]};
    add2[4] = pipe1[1];
    add2[5] = pipe1[3];
    add2[6] = pipe2[1];
end

MUL MUL0 (.mul1(mul1[0]), .mul2(mul2[0]), .out(mul_out[0]));
MUL MUL1 (.mul1(mul1[1]), .mul2(mul2[1]), .out(mul_out[1]));
MUL MUL2 (.mul1(mul1[2]), .mul2(mul2[2]), .out(mul_out[2]));
MUL MUL3 (.mul1(mul1[3]), .mul2(mul2[3]), .out(mul_out[3]));
MUL MUL4 (.mul1(mul1[4]), .mul2(mul2[4]), .out(mul_out[4]));
MUL MUL5 (.mul1(mul1[5]), .mul2(mul2[5]), .out(mul_out[5]));
MUL MUL6 (.mul1(mul1[6]), .mul2(mul2[6]), .out(mul_out[6]));
MUL MUL7 (.mul1(mul1[7]), .mul2(mul2[7]), .out(mul_out[7]));

ADD ADD0 (.add1(add1[0]), .add2(add2[0]), .out(add_out[0]));
ADD ADD1 (.add1(add1[1]), .add2(add2[1]), .out(add_out[1]));
ADD ADD2 (.add1(add1[2]), .add2(add2[2]), .out(add_out[2]));
ADD ADD3 (.add1(add1[3]), .add2(add2[3]), .out(add_out[3]));
ADD ADD4 (.add1(add1[4]), .add2(add2[4]), .out(add_out[4]));
ADD ADD5 (.add1(add1[5]), .add2(add2[5]), .out(add_out[5]));
ADD ADD6 (.add1(add1[6]), .add2(add2[6]), .out(add_out[6]));


    
//layer2(clk3)===================================================================================
wire empty;
reg ren; //每次flag3觸發ren也會觸發
reg [28:0] rdata;
reg [2:0] ct2; //每排好一次都會加1,加到7代表全部排好
reg [2:0] ct3;
reg [2:0] ct4;
reg flag3; //每次排好flag3都會pulse一次
reg flag4;
reg [28:0] sort [7:0];
reg [6:0] triger;
reg rdata_bigger;
wire [28:0] compared;

asyn_fifo fifo (.rclk(clk3), .wclk(clk2), .reset(reset), .wdata(pipe3), .wen(wen), .ren(ren), .full(full), .empty(empty), .rdata(rdata));

always@(posedge clk3 or posedge reset) begin
    if (reset)
        busy3 <= 1'b0;
    else if (&OUTPUT_addr_wr)
        busy3 <= 1'b0;
    else if (ready)
        busy3 <= 1'b1;
    else
        busy3 <= busy3;
end 

always@(posedge clk3 or posedge reset) begin
    if (reset) begin
        ren <= 1'b1;
        ct2 <= 3'd0;
        ct3 <= 3'd0;
        flag3 <= 1'b0;
        flag4 <= 1'b0;

        for(i=0;i<8;i=i+1)
            sort[i] <= 29'b11111111111111111111111111111;
    end
    else if (empty & ren)
    begin end
    else begin
        if((ren == 1'b1) || (&ct2))
            ren <= 1'b0;
        else if(flag3)
            ren <= 1'b1;

        if(flag3 & (!(&ct2)))
            ct2 <= ct2 + 3'd1;
        
        if(ren)
            ct3 <= 3'd0;
        else 
            ct3 <= ct3 + 3'd1;
        
        if(rdata_bigger & (!ren) & (!flag3))
            flag3 <= 1'b1;
        else
            flag3 <= 1'b0;

        if((&ct2) & flag3)
            flag4 <= 1'b1;

        if(rdata_bigger & (!ren) & (!flag3) & (!flag4))begin
            sort[ct3] <= rdata;
            for(i=1;i<8;i=i+1)begin
                if(ct3 < i)
                    sort[i] <= sort[i-1];
            end
        end
    end
end 

always@(posedge clk3 or posedge reset) begin
    if (reset) begin
        ct4 <= 3'd0;
        OUTPUT_cwr <= 1'b0;
        OUTPUT_data_wr <= 29'd0;
        OUTPUT_addr_wr <= 3'd0;
    end
    else if (flag4) begin
        ct4 <= (&ct4) ? ct4 : ct4 + 3'd1;
        OUTPUT_cwr <= 1'b1;
        OUTPUT_data_wr <= sort[ct4];
        OUTPUT_addr_wr <= ct4;
    end
end

assign compared = sort[ct3];
always@(*)begin
    case({compared[28],rdata[28]})
        2'b00: rdata_bigger = compared[27:0] < rdata[27:0];
        2'b01: rdata_bigger = 1'b0;
        2'b10: rdata_bigger = 1'b1;
        2'b11: rdata_bigger = compared[27:0] > rdata[27:0];
    endcase
end

endmodule

//module of multiplier and adder=================================================================

module MUL(
    input [21:0] mul1,
    input [4:0] mul2,
    output reg [25:0] out);

always@(*)begin
    if(mul1 == 22'd0 || mul2 == 5'd0)
        out = 26'd0;
    else begin
        out[25] = mul1[21]^mul2[4];
        out[24:0] = mul1[20:0]*mul2[3:0];
    end
end

endmodule

module ADD(
    input [28:0] add1,
    input [28:0] add2,
    output reg [28:0] out);

wire flag;
wire [27:0] plus,minus;
reg [27:0] big,smal;

assign flag = (add1[27:0] < add2[27:0]);
assign plus = big + smal;
assign minus = big - smal;

always@(*)begin
    if(flag)begin
        big = add2[27:0];
        smal = add1[27:0];
    end
    else begin
        big = add1[27:0];
        smal = add2[27:0];
    end
end

always@(*)begin
    casez({add1[28],add2[28],flag})
        3'b00z: out = {1'b0,plus};
        3'b11z: out = {1'b1,plus};
        3'b100: out = {1'b1,minus};
        3'b101: out = {1'b0,minus};
        3'b010: out = {1'b0,minus};
        3'b011: out = {1'b1,minus};
    endcase
end
endmodule