module BB(
           //Input Ports
           input clk,
           input rst_n,
           input in_valid,
           input [1:0] inning,   // Current inning number
           input half,           // 0: top of the inning, 1: bottom of the inning
           input [2:0] action,   // Action code

           //Output Ports
           output reg out_valid,  // result_reg output valid
           output reg [7:0] score_A,  // Score of team A (guest team)
           output reg [7:0] score_B,  // Score of team B (home team)
           output reg [1:0] result    // 0: Team A wins, 1: Team B wins, 2: Darw
       );

reg out_valid_reg,out_valid_reg2    ;
reg [7:0] score_A_reg,score_B_reg;
reg [1:0] result_reg;
reg change;
reg base1,base2,base3; //3個壘包,1代表有人,0代表沒有人
reg [1:0] out_num; //出局數
reg [2:0] score_point;
reg if_score;


//=============================================== output signal ========================================
always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        out_valid <= 1'd0;
    else
        out_valid <= (out_valid_reg2) ? 1'd1 : 1'd0;
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        score_A <= 8'd0;
    else
        score_A <= (out_valid_reg2) ? score_A_reg : 8'd0;
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        score_B <= 8'd0;
    else
        score_B <= (out_valid_reg2) ? score_B_reg : 8'd0;
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        result <= 2'd0;
    else
        result <= (out_valid_reg2) ? result_reg : 2'd0;
end

//=================================== output signal reg ==================================================

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        out_valid_reg <= 1'd0;
    else
        out_valid_reg <= (inning == 2'd3 && half && change) ? 1'd1 : 1'd0;
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        out_valid_reg2 <= 1'd0;
    else
        out_valid_reg2 <= out_valid_reg;
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        result_reg <= 2'd0;
    else
        result_reg <= (score_A_reg > score_B_reg) ? 2'd0 : ((score_A_reg == score_B_reg) ? 2'd2 : 2'd1);
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        score_A_reg <= 8'd0;
    else if (out_valid)
        score_A_reg <= 8'd0;
    else begin
        if (in_valid)
            score_A_reg <= (half) ? score_A_reg : score_A_reg + score_point;
        else
            score_A_reg <= score_A_reg;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        score_B_reg <= 8'd0;
    else if (out_valid)
        score_B_reg <= 8'd0;
    else begin
        if (in_valid)
            score_B_reg <= (half) ? ((inning == 2'd3) ? ((if_score) ? score_B_reg + score_point : score_B_reg) : score_B_reg + score_point) : score_B_reg;
        else
            score_B_reg <= score_B_reg;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        if_score <= 1'd1;
    else if (out_valid)
        if_score <= 1'd1;
    else
        if_score <= (inning == 2'd3 && ~half && change && (score_B_reg > score_A_reg)) ? 1'b0 : if_score;
end

//========================================== 計算得分情況 ======================================================================

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        score_point <= 3'd0;
    else begin
        if (in_valid) begin
            case (action)
                3'd0: score_point <= (base1 & base2 & base3) ? 3'd1 : 3'd0;
                3'd1: begin
                    if (out_num == 2'd2)
                        score_point <= (base2 & base3) ? 3'd2 : ((base2 | base3) ? 3'd1 : 3'd0);
                    else
                        score_point <= (base3) ? 3'd1 : 3'd0;
                end
                3'd2: begin
                    if (out_num == 2'd2)
                        score_point <= (base1 & base2 & base3) ? 3'd3 : ((base1 ^ base2 ^ base3) ? 3'd1 : ((base1 | base2 | base3) ? 3'd2 : 3'd0));
                    else
                        score_point <= (base2 & base3) ? 3'd2 : ((base2 | base3) ? 3'd1 : 3'd0);
                end
                3'd3: score_point <= (base1 & base2 & base3) ? 3'd3 : ((base1 ^ base2 ^ base3) ? 3'd1 : ((base1 | base2 | base3) ? 3'd2 : 3'd0));
                3'd4: score_point <= (base1 & base2 & base3) ? 3'd4 : ((base1 ^ base2 ^ base3) ? 3'd2 : ((base1 | base2 | base3) ? 3'd3 : 3'd1));
                3'd5: begin
                    if (out_num == 2'd2)
                        score_point <= 3'd0;
                    else
                        score_point <= (base3) ? 3'd1 : 3'd0;
                end
                3'd6: begin
                    case (out_num)
                    2'd0: score_point <= ((base3) ? 3'd1 : 3'd0);
                    2'd1: score_point <= (base1) ? 3'd0 : ((base3) ? 3'd1 : 3'd0);
                    2'd2: score_point <= 3'd0;
                    endcase
                end
                3'd7: begin
                    if (out_num == 2'd2)
                        score_point <= 3'd0;
                    else
                        score_point <= (base3) ? 3'd1 : 3'd0;
                end
                default: score_point <= 3'd0;
            endcase
        end
        else
            score_point <= score_point;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        out_num <= 2'd0;
    else if (change)
        out_num <= 2'd0;
    else begin
        if (in_valid) begin
            case (action)
                3'd0: out_num <= out_num;
                3'd1: out_num <= out_num;
                3'd2: out_num <= out_num;
                3'd3: out_num <= out_num;
                3'd4: out_num <= out_num;
                3'd5: out_num <= out_num + 2'd1;
                3'd6: out_num <= (base1) ? out_num + 2'd2 : out_num + 2'd1;
                3'd7: out_num <= out_num + 2'd1;
                default: out_num <= 2'd0;
            endcase
        end
        else
            out_num <= out_num;
    end
end

always @(*) begin
    case (out_num)
        2'd0: change = 1'b0;
        2'd1: change = (action == 3'd6) ? ((base1) ? 1'b1 : 1'b0) : 1'b0;
        2'd2: change = (action == 3'd5 || action == 3'd6 || action == 3'd7) ? 1'b1 : 1'b0;
        default: change = 1'b0;
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        base1 <= 1'd0;
    else if (change)
        base1 <= 1'd0;
    else begin
        if (in_valid) begin
            case (action)
                3'd0: base1 <= 1'b1;
                3'd1: base1 <= 1'b1;
                3'd2: base1 <= 1'b0;
                3'd3: base1 <= 1'b0;
                3'd4: base1 <= 1'b0;
                3'd5: base1 <= 1'b0;
                3'd6: base1 <= 1'b0;
                3'd7: base1 <= base1;
                default: base1 <= 1'b0;
            endcase
        end
        else
            base1 <= base1;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        base2 <= 1'd0;
    else if (change)
        base2 <= 1'd0;
    else begin
        if (in_valid) begin
            case (action)
                3'd0: base2 <= (base1) ? 1'b1 : base2;
                3'd1: base2 <= (base1) ? 1'b1 : 1'b0;
                3'd2: base2 <= 1'b1;
                3'd3: base2 <= 1'b0;
                3'd4: base2 <= 1'b0;
                3'd5: base2 <= (base1) ? 1'b1 : 1'b0;
                3'd6: base2 <= 1'b0;
                3'd7: base2 <= base2;
                default: base2 <= 1'b0;
            endcase
        end
        else
            base2 <= base2;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (~rst_n)
        base3 <= 1'd0;
    else if (change)
        base3 <= 1'd0;
    else begin
        if (in_valid) begin
            case (action)
                3'd0: base3 <= (base2 && base1) ? 1'b1 : base3;
                3'd1: base3 <= (base2) ? ((out_num == 2'd2) ? 1'b0 : 1'b1) : 1'b0;
                3'd2: base3 <= (out_num == 2'd2) ? 1'b0 : ((base1) ? 1'b1 : 1'b0);
                3'd3: base3 <= 1'b1;
                3'd4: base3 <= 1'b0;
                3'd5: base3 <= (base2) ? 1'b1 : 1'b0;
                3'd6: base3 <= (base2) ? 1'b1 : 1'b0;
                3'd7: base3 <= 1'b0;
                default: base3 <= 1'b0;
            endcase
        end
        else
            base3 <= base3;
    end
end

endmodule
