module CLK_1_MODULE(clk, in_valid, rst_n, message, mode, CRC, message_out , CRC_out , mode_out , ok);
input clk;
input rst_n;
input in_valid;
input [59:0] message;
input CRC;
input mode;

output [59:0] message_out;
output CRC_out,mode_out;
output reg ok;
//==============================
reg [59:0] message_reg;
reg CRC_reg,mode_reg;
reg flag;

assign message_out = message_reg;
assign CRC_out = CRC_reg;
assign mode_out = mode_reg;

always@(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        message_reg <= 60'd0;
        CRC_reg <= 1'b0;
        mode_reg <= 1'b0;
    end
    else if (in_valid)begin
        message_reg <= message;
        CRC_reg <= CRC;
        mode_reg <= mode;
    end
end

always@(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        flag <= 1'b0;
        ok <= 1'b0;
    end
    else begin
        flag <= in_valid;
        ok <= flag;
    end
end

endmodule


module CLK_2_MODULE(clk, , rst_n, in_valid, mode, message, CRC , out , finish);
input clk;
input rst_n;
input in_valid;
input mode;
input [59:0] message;
input CRC;

output reg [59:0] out;
output reg finish;
//================================================================
parameter poly5 = 9'b000101011 , poly8 = 9'b100110001;
reg [59:0] message_rec; //message_receiver
wire start;
reg flag0;
reg [5:0] ct; //counter;
reg [8:0] xor_in0,xor_in1,xor_out;
reg [8:0] xor_out_reg;

assign start = (ct == 6'd59);
always@(*)begin
    casez({CRC,mode})
        2'bz1: message_rec = message;
        2'b00: message_rec = {message[51:0],8'd0};
        2'b10: message_rec = {message[54:0],5'd0};
    endcase
end
always@(*)begin
    xor_out = flag0 ? xor_out_reg : (xor_in0 ^ xor_in1);
    casez({start,CRC,xor_out_reg[7]})
        3'b10z:begin
            xor_in0 = message_rec[59:51];
            xor_in1 = message_rec[59] ? poly8 : 9'd0;
        end
        3'b11z:begin
            xor_in0 = {3'd0,message_rec[59:54]};
            xor_in1 = message_rec[59] ? poly5 : 9'd0;
        end
        3'b000:begin
            xor_in0 = {xor_out_reg,message_rec[ct-6'd8]};
            xor_in1 = 9'd0;
        end 
        3'b001:begin
            xor_in0 = {xor_out_reg,message_rec[ct-6'd8]};
            xor_in1 = poly8;
        end
        3'b010:begin
            xor_in0 = {3'd0,xor_out_reg[7:3],message_rec[ct-6'd5]};
            xor_in1 = 9'd0;
        end
        3'b011:begin
            xor_in0 = {3'd0,xor_out_reg[7:3],message_rec[ct-6'd5]};
            xor_in1 = poly5;
        end
    endcase
end

always@(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        xor_out_reg <= 9'd0;
    end
    else begin
        if(CRC)
            xor_out_reg <= {xor_out[5:0],3'd0};
        else
            xor_out_reg <= xor_out[8:0];
    end
end

always@(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        flag0 <= 1'b1;
    end
    else begin
        case({in_valid,finish})
            2'b10: flag0 <= 1'b0;
            2'b01: flag0 <= 1'b1;
            default: flag0 <= flag0;
        endcase
    end
end

always@(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        finish <= 1'b0;
        ct <= 6'd59;
    end
    else if (flag0) begin end

    else if(finish)begin
        finish <= ~finish;
        ct <= 6'd59;
    end
    else begin
        ct <= ct - 6'd1;
        finish <= (CRC) ? (ct == 6'd6) : (ct == 6'd9);
    end
end

always@(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        out <= 60'd0;
    end
    else if(finish)begin
        case({mode,CRC})
            2'b00: out <= {message[51:0],xor_out[7:0]};
            2'b01: out <= {message[54:0],xor_out[4:0]};
            default:begin
                if(xor_out == 9'd0)
                    out <= 60'd0;
                else
                    out <= 60'hfffffffffffffff;
            end
        endcase
    end
end

endmodule

module CLK_3_MODULE(clk, in_valid, rst_n, result, out_valid, out);
input clk;
input rst_n;
input in_valid;
input [59:0] result;
output reg out_valid;
output reg [59:0] out;

always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
        out_valid <= 1'b0;
    else
        out_valid <= in_valid;
end

always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
        out <= 60'd0;
    else if(in_valid)
        out <= result;
    else
        out <= 60'd0;
end

endmodule
