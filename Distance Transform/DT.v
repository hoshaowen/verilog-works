module DT(
    input clk,
    input reset,
    output reg done,
    output reg sti_rd,
    output reg [9:0] sti_addr,
    input [15:0] sti_di,
    output reg res_wr,
    output reg res_rd,
    output reg [13:0] res_addr,
    output reg [7:0] res_do,
    input [7:0] res_di);

    parameter idle = 4'd0;
    parameter bi_pixel_read = 4'd1;
    parameter bi_pixel_write = 4'd2;
    parameter forwardpass = 4'd3;
    parameter forwardpass_center_read = 4'd4;
    parameter forwardpass_compare_read = 4'd5;
    parameter forwardpass_write = 4'd6;
    parameter backwardpass = 4'd7;
    parameter backwardpass_center_read = 4'd8;
    parameter backwardpass_compare_read = 4'd9;
    parameter backwardpass_write = 4'd10;
    parameter finish = 4'd11;
    parameter wait3 = 4'd14;
    parameter wait4 = 4'd15;

    reg [3:0] state;
    reg [3:0] next_state;
    reg [3:0] bi_pixel_pos;
    reg [1:0] pixel_compare_pos;
    reg [13:0] res_addr_buf;
    reg [7:0] res_do_buf;

//====================================================================
//FSM

    always@(posedge clk or negedge reset) begin
        if (~reset)
            state <= idle;
        else
            state <= next_state;
    end

    always@(*)begin
        case (state)
            idle: next_state = sti_rd ? bi_pixel_write : idle;
            bi_pixel_read: next_state = bi_pixel_write;
            bi_pixel_write: begin
                if (sti_addr==10'b1111111111) begin
                    if (bi_pixel_pos==4'd0)
                        next_state = forwardpass;
                    else
                        next_state = bi_pixel_write;
                end
                else 
                    next_state = (bi_pixel_pos==4'd0) ? bi_pixel_read : bi_pixel_write;
            end
            forwardpass: next_state = forwardpass_center_read;
            forwardpass_center_read: next_state = forwardpass_compare_read;
            forwardpass_compare_read: next_state = (&pixel_compare_pos) ? forwardpass_write : forwardpass_compare_read;
            forwardpass_write: next_state = wait3;
            backwardpass: next_state = backwardpass_center_read;
            backwardpass_center_read: next_state = backwardpass_compare_read;
            backwardpass_compare_read: next_state = (&pixel_compare_pos) ? backwardpass_write : backwardpass_compare_read;
            backwardpass_write: next_state = wait4;
            finish: next_state = finish;
            wait3: next_state = (&res_addr) ? backwardpass : forwardpass_center_read;
            wait4: next_state = (res_addr_buf==14'd0) ? finish : backwardpass_center_read;
        endcase
    end

//=================================================================================
//觸發信號處理

    always@(posedge clk or negedge reset) begin
        if(~reset)
            sti_rd <= 1'b0;
        else
            sti_rd <= 1'b1;
    end

    always@(posedge clk or negedge reset)begin
        if (~reset)
            res_wr <= 1'b0;
        else begin
            if (state==bi_pixel_write || state==forwardpass_write || state==backwardpass_write)
                res_wr <= 1'b1;
            else
                res_wr <= 1'b0;
        end
    end

    always@(posedge clk or negedge reset)begin
        if (~reset)
            res_rd <= 1'b0;
        else begin
            if (state>=forwardpass)
                res_rd <= 1'b1;
            else
                res_rd <= 1'b0;
        end
    end

//=======================================================================
//sit_ROM資料提取

    always@(posedge clk or negedge reset) begin
        if (~reset)
            sti_addr <= 10'd0;
        else begin
                if (state==bi_pixel_read)
                    sti_addr <= sti_addr + 10'd1;
                else 
                    sti_addr <= sti_addr;
        end
    end

    always@(posedge clk or negedge reset) begin
        if (~reset)
            bi_pixel_pos <= 4'd15;
        else begin
            if (state==bi_pixel_write)
                bi_pixel_pos <= bi_pixel_pos-4'd1;
            else
                bi_pixel_pos <= bi_pixel_pos;
        end
    end

//======================================================================
//res_RAM的存取

    always@(posedge clk or negedge reset) begin
        if (~reset)
            res_addr <=  14'd0;
        else begin
            case (state)
                bi_pixel_read: res_addr <= res_addr_buf;
                bi_pixel_write: res_addr <= res_addr_buf;
                forwardpass_center_read: res_addr <= (res_addr_buf[13:7]==7'd0 || res_addr_buf[6:0]==7'd0) ? res_addr_buf : res_addr_buf - 14'd129;
                forwardpass_compare_read : begin
                    casez (pixel_compare_pos)
                        2'b00: res_addr <= (res_addr_buf[13:7]==7'd0 || res_addr_buf[6:0]==7'd0) ? res_addr_buf : res_addr_buf - 14'd129;
                        2'b01: res_addr <= (res_addr_buf[13:7]==7'd0) ? res_addr_buf : res_addr_buf - 14'd128;
                        2'b10: res_addr <= (res_addr_buf[13:7]==7'd0 || res_addr_buf[6:0]==7'b1111111) ? res_addr_buf : res_addr_buf - 14'd127;
                        2'b11: res_addr <= ( res_addr_buf[6:0]==7'd0) ? res_addr_buf : res_addr_buf - 14'd1;
                    endcase
                end
                forwardpass_write: res_addr <= res_addr_buf;
                backwardpass_center_read: res_addr <= (res_addr_buf[13:7]==7'b1111111 || res_addr_buf[6:0]==7'b1111111) ? res_addr_buf : res_addr_buf + 14'd129;
                backwardpass_compare_read : begin
                    casez (pixel_compare_pos)
                        2'b00: res_addr <= (res_addr_buf[13:7]==7'b1111111 || res_addr_buf[6:0]==7'b1111111) ? res_addr_buf : res_addr_buf + 14'd129;
                        2'b01: res_addr <= (res_addr_buf[13:7]==7'b1111111) ? res_addr_buf : res_addr_buf + 14'd128;
                        2'b10: res_addr <= (res_addr_buf[13:7]==7'b1111111 || res_addr_buf[6:0]==7'd0) ? res_addr_buf : res_addr_buf + 14'd127;
                        2'b11: res_addr <= (res_addr_buf[6:0]==7'b1111111) ? res_addr_buf : res_addr_buf + 14'd1;
                    endcase
                end
                backwardpass_write: res_addr <= res_addr_buf;
                wait3: res_addr <= res_addr_buf;
                wait4: res_addr <= res_addr_buf;
                default: res_addr <= res_addr;
            endcase
        end
    end

    always@(posedge clk or negedge reset) begin
        if (~reset)
            res_addr_buf <= 14'd0;
        else begin
            case (state)
                bi_pixel_write: res_addr_buf <= res_addr_buf + 14'd1;
                forwardpass: res_addr_buf <= 14'd0;
                forwardpass_write: res_addr_buf <= res_addr_buf + 14'd1;
                backwardpass: res_addr_buf <= 14'b11111111111111;
                backwardpass_write: res_addr_buf <= res_addr_buf - 14'd1;
                default: res_addr_buf <= res_addr_buf;
            endcase
        end
    end

//================================================================================
//DT運算

    always@(posedge clk or negedge reset) begin
        if (~reset)
            res_do <= 8'd0;
        else begin
            case (state)
                bi_pixel_write: res_do <= {7'b0000000,sti_di[bi_pixel_pos]};
                forwardpass: res_do <= 8'd0;
                forwardpass_center_read: res_do <= 8'b11111111;
                forwardpass_compare_read: res_do <= (res_do < res_di) ? res_do : res_di;
                forwardpass_write: res_do <= (res_do_buf==0) ? res_do_buf : ((res_do < res_di) ? res_do+8'd1 : res_di+8'd1);
                backwardpass: res_do <= 8'd0;
                backwardpass_center_read: res_do <= 8'b11111111;
                backwardpass_compare_read: res_do <= (res_do < res_di) ? res_do : res_di;
                backwardpass_write: begin
                    if (res_do_buf==0)
                        res_do <= res_do_buf;
                    else begin
                        if (res_do < res_di)
                            res_do <= ((res_do_buf < res_do+8'd1) ? res_do_buf : res_do+8'd1);
                        else
                            res_do <= ((res_do_buf < res_di+8'd1) ? res_do_buf : res_di+8'd1);
                    end
                end
                default: res_do <= res_do;
            endcase
        end
    end

    always@(posedge clk or negedge reset) begin
        if (~reset)
            res_do_buf <= 8'd0;
        else
            res_do_buf <= (state==forwardpass_center_read || state==backwardpass_center_read) ? res_di : res_do_buf;
    end

    always@(posedge clk or negedge reset) begin
        if (~reset)
            pixel_compare_pos <= 2'd0;
        else
            pixel_compare_pos <= (state==forwardpass_center_read || state==forwardpass_compare_read || state==backwardpass_center_read || state==backwardpass_compare_read) ? pixel_compare_pos+2'd1 : 2'd0;
    end

//=================================================================================
//運算結束

    always@(posedge clk or negedge reset) begin
        if (~reset)
            done <= 1'b0;
        else
            done <= (state==finish) ? 1'b1 : 1'b0;
    end

endmodule