`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/01/09 13:36:27
// Design Name: 
// Module Name: CONV
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module  CONV(clk, reset, busy, ready, iaddr, idata, cwr, caddr_wr, cdata_wr, crd, caddr_rd, cdata_rd, csel);
input		  clk;
input		  reset;
input         ready;
input [19:0] cdata_rd;
input signed [19:0] idata;
output reg busy;
output reg cwr;
output reg crd;
output reg [11:0] iaddr;
output reg [11:0] caddr_wr;
output reg [19:0] cdata_wr;
output reg [11:0] caddr_rd;
output reg [2:0] csel;

parameter signed ker0_bias = 36'h013100000, ker1_bias = 36'hf72950000;
parameter signed ker0_0 = 20'h0a89e, ker0_1 = 20'h092d5, ker0_2 = 20'h06d43;
parameter signed ker0_3 = 20'h01004, ker0_4 = 20'hf8f71, ker0_5 = 20'hf6e54;
parameter signed ker0_6 = 20'hfa6d7, ker0_7 = 20'hfc834, ker0_8 = 20'hfac19;
parameter signed ker1_0 = 20'hfdb55, ker1_1 = 20'h02992, ker1_2 = 20'hfc994;
parameter signed ker1_3 = 20'h050fd, ker1_4 = 20'h02f20, ker1_5 = 20'h0202d;
parameter signed ker1_6 = 20'h03bd7, ker1_7 = 20'hfd369, ker1_8 = 20'h05e68;

reg [3:0] counter, counterbuff;
reg [11:0] center_counter;
reg signed [39:0] adder0,adder1;
reg signed [19:0] storelay0_0, storelay0_1;
reg signed [19:0] mul_0, mul_1, mul_2, mul_3;
wire signed [35:0] compute0, compute1;
wire signed [20:0] round0,round1;

reg lay0finish;
reg pooling;
reg [19:0] compare;

reg lay1finish;
reg flatten;
reg [19:0] flattenbuff;

//============================== 狀態信號==============================
//===== csel, busy =====

always@(posedge clk or posedge reset) begin
    if (reset)
        csel <= 3'd0;
    else begin
        case (csel)
            3'd0: begin
                if (flatten | lay1finish)
                    csel <= 3'd3;
                else if (counterbuff == 4'd11 | pooling | lay0finish)
                    csel <= 3'd1;
                else
                    csel <= csel;
            end
            3'd1: begin
                if (pooling)
                    csel <= (counter == 4'd5) ? 3'd3 : csel;
                else
                    csel <= 3'd2;
            end
            3'd2: begin
                if (pooling)
                    csel <= (counter == 4'd5) ? 3'd4 : csel;
                else
                    csel <= 3'd0;
            end
            3'd3: csel <= (flatten) ? 3'd5 : 3'd2;
            3'd4: begin
                if (flatten)
                    csel <= 3'd5;
                else 
                    csel <= (caddr_wr == 12'd1023) ? 3'd0 : 3'd1;
            end
            3'd5: begin
                    if (counter == 3'd2)
                        csel <= 3'd4;
                    else if (counter == 3'd5)
                        csel <= 3'd3;
                    else
                        csel <= csel;
            end
                    
        endcase
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        busy <= 1'b0;
    else if (center_counter == 12'd2047 & flatten)
        busy <= 1'b0;
    else if (ready)
        busy <= 1'b1;
    else
        busy <= busy;
end    
//============================== 寫入信號處理 ==============================
//===== cwr, caddr_wr, cdata_wr =====

always@(posedge clk or posedge reset) begin
    if (reset)
        cwr <= 1'b0;
    else begin
        if (flatten)
            cwr <= (counter == 4'd1 | counter == 4'd4) ? 1'b1 : 1'b0;
        else if (pooling)
            cwr <= (counter == 4'd5) ? 1'b1 : 1'b0;
        else begin
            if (counterbuff == 4'd11 | counterbuff == 4'd0)
                cwr <= 1'b1;
            else
                cwr <= 1'b0;
        end
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        caddr_wr <= 12'd0;
    else if (lay0finish | lay1finish)
        caddr_wr <= 12'd0;
    else if (flatten)
        caddr_wr <= (cwr) ? caddr_wr + 12'd1 : caddr_wr;
    else if (pooling) begin
        if (csel == 3'd4)
            caddr_wr <= caddr_wr + 12'd1;
        else
            caddr_wr <= caddr_wr;
    end
    else if (csel == 3'd2)
        caddr_wr <= center_counter;
    else
        caddr_wr <= caddr_wr;
end

always@(posedge clk or posedge reset) begin
    if (reset)
        cdata_wr <= 20'd0;
    else if (flatten)
        cdata_wr <= flattenbuff;
    else if (pooling) begin
        if (counter == 4'd5)
            cdata_wr <= compare;
        else
            cdata_wr <= 20'd0;
    end
    else if (counterbuff == 4'd11)
        cdata_wr <= storelay0_0;
    else if (cwr == 3'd1)
        cdata_wr <= storelay0_1;
    else
        cdata_wr <= cdata_wr;
end

//============================== 讀取信號處理 ==============================
//===== cwd, caddr_rd, cdata_rd =====

always@(posedge clk or posedge reset) begin
    if (reset)
        crd <= 1'b0;
    else if (flatten)
        crd <= (counter == 4'd2 | counter == 4'd5) ? 1'b1 : 1'b0;
    else if ((pooling & ~(flatten) & ~(counter == 4'd5)) | lay0finish | lay1finish)
        crd <= 1'b1;
    else
        crd <= 1'b0;
end

always@(posedge clk or posedge reset) begin
    if (reset)
        caddr_rd <= 12'd0;
    else if (lay1finish) 
        caddr_rd <= 12'd0;
    else begin
        if (flatten)
            caddr_rd <= (counter == 4'd5) ? caddr_rd + 12'd1 : caddr_rd;
        else if (pooling) begin
            case (counter)
                4'd0: caddr_rd <= center_counter;
                4'd1: caddr_rd <= center_counter + 12'd1;
                4'd2: caddr_rd <= center_counter + 12'd64;
                4'd3: caddr_rd <= center_counter + 12'd65;
                default: caddr_rd <= 12'd0;
            endcase
        end
        else
            caddr_rd <= 12'd0;
    end
end

//============================== layer0 ==============================
//===== iaddr, center_counter, counter, counterbuff=====

always@(posedge clk or posedge reset) begin
    if(reset)
        iaddr <= 12'd0;
    else begin
        case (counter)
            4'd0: iaddr <= center_counter - 12'd65;
            4'd1: iaddr <= center_counter - 12'd64;
            4'd2: iaddr <= center_counter - 12'd63;
            4'd3: iaddr <= center_counter - 12'd1;
            4'd4: iaddr <= center_counter;
            4'd5: iaddr <= center_counter + 12'd1;
            4'd6: iaddr <= center_counter + 12'd63;
            4'd7: iaddr <= center_counter + 12'd64;
            4'd8: iaddr <= center_counter + 12'd65;
        endcase
    end
end

always@(posedge clk or posedge reset) begin
    if(reset)
        center_counter <= 12'd0;
    else if (lay0finish | lay1finish)
        center_counter <= 12'd0;
    else if (&center_counter)
        center_counter <= center_counter;
    else begin
        if (flatten)
            center_counter <= (counter == 4'd5) ? center_counter + 12'd1 : center_counter;
        else if (pooling) begin
            if (counter == 4'd5 & csel == 3'd2)
                center_counter <= (&center_counter[5:1]) ? center_counter + 12'd66 :  center_counter + 12'd2;
            else
                center_counter <= center_counter;
        end
        else
            center_counter <= (counter == 4'd11) ? center_counter + 12'd1 : center_counter;
    end
end

always@(posedge clk or posedge reset) begin
    if(reset)
        counter <= 4'd0;
    else if (lay0finish | lay1finish)
        counter <= 4'd0;
    else begin
        if (flatten)
            counter <= (counter == 4'd5) ? 4'd0 :counter + 4'd1;
        else if (pooling)
            counter <= (counter == 4'd5) ? 4'd0 :counter + 4'd1;
        else begin
            if (counter == 4'd11)
                counter <= 4'd0;
            else
                counter <= counter + 4'd1;
        end
    end
end

always@(posedge clk or posedge reset) begin
    if(reset)
        counterbuff <= 4'd0;

    else
        counterbuff <= counter;
end

//===== mul_0, mul_1, mul_2, mul_3 ==============================

always@(posedge clk or posedge reset) begin
    if (reset)
        mul_0 <= 20'd0;
    else begin
        casez (center_counter)
            12'b000000000000: begin
                case (counterbuff)
                    4'd0: mul_0 <= 20'd0;
                    4'd1: mul_0 <= 20'd0;
                    4'd2: mul_0 <= 20'd0;
                    4'd3: mul_0 <= 20'd0;
                    4'd6: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            12'b000000111111: begin
                case (counterbuff)
                    4'd0: mul_0 <= 20'd0;
                    4'd1: mul_0 <= 20'd0;
                    4'd2: mul_0 <= 20'd0;
                    4'd5: mul_0 <= 20'd0;
                    4'd8: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            12'b111111000000: begin
                case (counterbuff)
                    4'd0: mul_0 <= 20'd0;
                    4'd3: mul_0 <= 20'd0;
                    4'd6: mul_0 <= 20'd0;
                    4'd7: mul_0 <= 20'd0;
                    4'd8: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            12'b111111111111: begin
                case (counterbuff)
                    4'd2: mul_0 <= 20'd0;
                    4'd5: mul_0 <= 20'd0;
                    4'd6: mul_0 <= 20'd0;
                    4'd7: mul_0 <= 20'd0;
                    4'd8: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            12'b000000zzzzzz: begin
                case (counterbuff)
                    4'd0: mul_0 <= 20'd0;
                    4'd1: mul_0 <= 20'd0;
                    4'd2: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            12'bzzzzzz000000: begin
                case (counterbuff)
                    4'd0: mul_0 <= 20'd0;
                    4'd3: mul_0 <= 20'd0;
                    4'd6: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            12'bzzzzzz111111: begin
                case (counterbuff)
                    4'd2: mul_0 <= 20'd0;
                    4'd5: mul_0 <= 20'd0;
                    4'd8: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            12'b111111zzzzzz: begin
                case (counterbuff)
                    4'd6: mul_0 <= 20'd0;
                    4'd7: mul_0 <= 20'd0;
                    4'd8: mul_0 <= 20'd0;
                    default: mul_0 <= idata;
                endcase
            end
            default: mul_0 <= idata;
        endcase
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        mul_1 <= 20'd0;
    else begin
        case (counterbuff)
                4'd0: mul_1 <= ker0_0;
                4'd1: mul_1 <= ker0_1;
                4'd2: mul_1 <= ker0_2;
                4'd3: mul_1 <= ker0_3;
                4'd4: mul_1 <= ker0_4;
                4'd5: mul_1 <= ker0_5;
                4'd6: mul_1 <= ker0_6;
                4'd7: mul_1 <= ker0_7;
                4'd8: mul_1 <= ker0_8;
                default: mul_1 <= 20'd0;
        endcase
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        mul_2 <= 20'd0;
    else begin
        casez (center_counter)
            12'b000000000000: begin
                case (counterbuff)
                    4'd0: mul_2 <= 20'd0;
                    4'd1: mul_2 <= 20'd0;
                    4'd2: mul_2 <= 20'd0;
                    4'd3: mul_2 <= 20'd0;
                    4'd6: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            12'b000000111111: begin
                case (counterbuff)
                    4'd0: mul_2 <= 20'd0;
                    4'd1: mul_2 <= 20'd0;
                    4'd2: mul_2 <= 20'd0;
                    4'd5: mul_2 <= 20'd0;
                    4'd8: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            12'b111111000000: begin
                case (counterbuff)
                    4'd0: mul_2 <= 20'd0;
                    4'd3: mul_2 <= 20'd0;
                    4'd6: mul_2 <= 20'd0;
                    4'd7: mul_2 <= 20'd0;
                    4'd8: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            12'b111111111111: begin
                case (counterbuff)
                    4'd2: mul_2 <= 20'd0;
                    4'd5: mul_2 <= 20'd0;
                    4'd6: mul_2 <= 20'd0;
                    4'd7: mul_2 <= 20'd0;
                    4'd8: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            12'b000000zzzzzz: begin
                case (counterbuff)
                    4'd0: mul_2 <= 20'd0;
                    4'd1: mul_2 <= 20'd0;
                    4'd2: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            12'bzzzzzz000000: begin
                case (counterbuff)
                    4'd0: mul_2 <= 20'd0;
                    4'd3: mul_2 <= 20'd0;
                    4'd6: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            12'bzzzzzz111111: begin
                case (counterbuff)
                    4'd2: mul_2 <= 20'd0;
                    4'd5: mul_2 <= 20'd0;
                    4'd8: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            12'b111111zzzzzz: begin
                case (counterbuff)
                    4'd6: mul_2 <= 20'd0;
                    4'd7: mul_2 <= 20'd0;
                    4'd8: mul_2 <= 20'd0;
                    default: mul_2 <= idata;
                endcase
            end
            default: mul_2 <= idata;
        endcase
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        mul_3 <= 20'd0;
    else begin
        case (counterbuff)
                4'd0: mul_3 <= ker1_0;
                4'd1: mul_3 <= ker1_1;
                4'd2: mul_3 <= ker1_2;
                4'd3: mul_3 <= ker1_3;
                4'd4: mul_3 <= ker1_4;
                4'd5: mul_3 <= ker1_5;
                4'd6: mul_3 <= ker1_6;
                4'd7: mul_3 <= ker1_7;
                4'd8: mul_3 <= ker1_8;
                default: mul_3 <= 20'd0;
        endcase
    end
end

//===== adder0, adder1, storelay0_0, storelay0_1, compute0, compute1 =====

always@(posedge clk or posedge reset) begin
    if (reset)
        adder0 <= 40'd0;
    else if (counterbuff == 4'd0)
        adder0 <= 40'd0;
    else
        adder0 <= adder0 + (mul_0 * mul_1);
end

always@(posedge clk or posedge reset) begin
    if (reset)
        adder1 <= 40'd0;
    else if (counterbuff == 4'd0)
        adder1 <= 40'd0;
    else
        adder1 <= adder1 + (mul_2 * mul_3);
end

always@(posedge clk or posedge reset) begin
    if (reset)
        storelay0_0 <= 20'd0;
    else begin
        if (counter == 4'd11) begin
            if (round0[20])
                storelay0_0 <= 20'd0;
            else
                storelay0_0 <= round0[20:1];
        end
        else
            storelay0_0 <= storelay0_0;
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        storelay0_1 <= 20'd0;
    else begin
        if (counter == 4'd11) begin
            if (round1[20])
                storelay0_1 <= 20'd0;
            else
                storelay0_1 <= round1[20:1];
        end
        else
            storelay0_1 <= storelay0_1;
    end
end

assign compute0 = adder0[35:0] + ker0_bias;
assign compute1 = adder1[35:0] + ker1_bias;
assign round0 = {compute0[35], compute0[34:15] + $signed(20'd1)};
assign round1 = {compute1[35], compute1[34:15] + $signed(20'd1)};
//============================== layer1 ==============================
//===== lay0finish, pooling, compare ======================

always@(posedge clk or posedge reset) begin
    if (reset)
        lay0finish <= 1'b0;
    else begin
        if ((&center_counter) & (&caddr_wr) & csel == 3'd2)
            lay0finish <= 1'b1;
        else
            lay0finish <= 1'b0;
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        pooling <= 1'b0;
    else if (lay0finish)
        pooling <= 1'b1;
    else
        pooling <= pooling;
end

always@(posedge clk or posedge reset) begin
    if (reset)
        compare <= 20'd0;
    else begin
        if (counter == 4'd0)
            compare <= cdata_rd;
        else begin
            if (compare >= cdata_rd)
                compare <= compare;
            else
                compare <= cdata_rd;
        end
    end
end

//============================== layer2 ==============================
//===== lay0finish, pooling, compare ======================

always@(posedge clk or posedge reset) begin
    if (reset)
        lay1finish <= 1'b0;
    else begin
        if (caddr_wr == 12'd1023 & csel == 3'd4 & pooling & ~(flatten))
            lay1finish <= 1'b1;
        else
            lay1finish <= 1'b0;
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        flatten <= 1'b0;
    else if (lay1finish)
        flatten <= 1'b1;
    else
        flatten <= flatten;
end

always@(posedge clk or posedge reset) begin
    if (reset)
        flattenbuff <= 19'd0;
    else begin
        if (flatten)
            flattenbuff <= cdata_rd;
        else
            flattenbuff <= 19'd0;
    end
end

endmodule
