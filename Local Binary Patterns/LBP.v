`timescale 1ns/10ps
module LBP ( clk, reset, gray_addr, gray_req, gray_ready, gray_data, lbp_addr, lbp_valid, lbp_data, finish);
input clk;
input reset;
output reg [13:0] gray_addr;
output reg gray_req;
input gray_ready;
input [7:0] gray_data;
output reg [13:0] lbp_addr;
output reg lbp_valid;
output reg [7:0] lbp_data;
output reg  finish;

// gray_req後，先抓兩個pixel,一個放pixel_center，一個放pixel_compare，兩個比較完後，將結果放在暫存器
//然後換下一個pixel_compare進來，等8個pixel_compare都比較完後，將計算結果回傳，然後換下一個pixel_center

reg [7:0] pixel_center;
reg [7:0] pixel_center_reg;
reg [7:0] pixel_compare;
reg [7:0] pixel_compare_reg;
reg [2:0] i;
reg [13:0] center_addr;
reg first_state,state;

always@(posedge clk or posedge reset) begin
    if (reset)
        center_addr <= 14'd0;
    else begin
        if (first_state)
            center_addr <= center_addr+14'd1;
        else
            center_addr <= center_addr;
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        first_state <= 0;
    else begin
        if (gray_req) begin
            casez (center_addr)
                14'b0000000zzzzzzz: first_state <= 1'b1;
                14'bzzzzzzz1111111: first_state <= 1'b1;
                14'b1111111zzzzzzz: first_state <= 1'b1;
                default: first_state <= (i==3'd6);
            endcase
        end
        else
            first_state <= 1'b0;
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        gray_req <= 0;
    else
        gray_req <= gray_ready;
end



always@(posedge clk or posedge reset) begin
    if (reset)
        i <= 3'd0;
    else begin
        if (first_state | lbp_valid)
            i <= i;
        else begin
            if (state) 
                i <= 3'd0;
            else
                i <= i+3'd1;
        end
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        state <= 0;
    else
        state <= lbp_valid ? 1:0;
end

always@(posedge clk or posedge reset) begin
    if (reset)
        lbp_valid <= 0;
    else
        lbp_valid <= first_state ? 1:0;
end

//=====================================================
//資料提取

always@(posedge clk or posedge reset)begin
    if (reset)
        gray_addr <= 0;
    else begin
        if (lbp_valid)
            gray_addr <= center_addr;
        else begin
            case (i)
                3'd0: gray_addr <= center_addr - 14'd128;
                3'd1: gray_addr <= center_addr - 14'd127;
                3'd2: gray_addr <= center_addr - 14'd1;
                3'd3: gray_addr <= center_addr + 14'd1;
                3'd4: gray_addr <= center_addr + 14'd127;
                3'd5: gray_addr <= center_addr + 14'd128;
                3'd6: gray_addr <= center_addr + 14'd129;
                3'd7: gray_addr <= center_addr - 14'd129;
            endcase
        end
    end
end

//===============================================================
//LBP運算

always@(*) begin
    if (state)
        pixel_center <= gray_data;
    else
        pixel_center <= pixel_center_reg;   
end

always @(posedge clk or posedge reset)begin
    if(reset)
    pixel_center_reg <= 8'd0;
    else begin
        if (center_addr >= 14'd128)
            pixel_center_reg <= pixel_center;
        else
            pixel_center_reg <= pixel_center_reg;
    end
end

always@(*) begin
    if (~state)
        pixel_compare = gray_data;
    else
        pixel_compare = pixel_compare_reg;
end

always @(posedge clk or posedge reset)begin
    if(reset)
    pixel_compare_reg <= 8'd0;
    else begin
        if (center_addr >= 14'd128)
            pixel_compare_reg <= pixel_compare;
        else
            pixel_compare_reg <= pixel_compare_reg;
    end
end

//=================================================================================
//資料存入

always@(posedge clk or posedge reset) begin
    if (reset)
        lbp_addr <= 14'd0;
    else begin
        if (state)
            lbp_addr <= center_addr;
        else
            lbp_addr <= lbp_addr;
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        lbp_data <= 8'd0;
    else begin
        casez (center_addr)
            14'b0000000zzzzzzz: lbp_data <= 8'd0;
            14'bzzzzzzz1111111: lbp_data <= 8'd0;
            14'bzzzzzzz0000000: lbp_data <= 8'd0;
            14'b1111111zzzzzzz: lbp_data <= 8'd0;
            default: lbp_data[i] <= (pixel_compare>=pixel_center) ? 1:0;
        endcase
    end
end

always@(posedge clk or posedge reset) begin
    if (reset)
        finish <= 0;
    else
        finish <= #5 &center_addr;
end
endmodule



