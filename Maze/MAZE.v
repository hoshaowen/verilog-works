module MAZE( clk, rst_n, in_valid, in, out_valid, out);
input clk;
input rst_n;
input in_valid;
input in;
output reg out_valid;
output reg [1:0] out;
//============================================================================
parameter idle = 2'd0 , input_state = 2'd1 , compute_state = 2'd2 , output_state = 2'd3;
parameter right = 2'd0 , down = 2'd1 , left = 2'd2 , up = 2'd3;
integer i,j;

reg [1:0] state,next_state;
reg [4:0] row,column;
reg [18:0] maze [18:0];
reg [16:0] can_move_up [16:0];
reg [16:0] can_move_down [16:0];
reg [16:0] can_move_right [16:0];
reg [16:0] can_move_left [16:0];
reg [16:0] maze_change [16:0];
reg [16:0] if_same [16:0];
reg [16:0] if_output_state;
reg [9:0] now_position;
reg [1:0] last_out;
reg [1:0] direction;

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        now_position <= {5'd0,5'd0};
    else if (state == output_state && next_state == output_state) begin
        case (direction)
            right: now_position <= {(now_position[9:5] + 5'd1),now_position[4:0]};
            down: now_position <= {now_position[9:5],(now_position[4:0] + 5'd1)};
            left: now_position <= {(now_position[9:5] - 5'd1),now_position[4:0]};
            up: now_position <= {now_position[9:5],(now_position[4:0] - 5'd1)};
        endcase
    end
    else 
        now_position <= {5'd0,5'd0};
end     

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        last_out <= right;
    else
        last_out <= direction;
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        out_valid <= 1'b0;
    else 
        out_valid <= (state == output_state && next_state == output_state);
end

always@(posedge clk or negedge rst_n)begin
    if (~rst_n)
        out <= right;
    else
        out <= (state == output_state && next_state == output_state) ? direction : right;
end

always@(*)begin
    if (now_position == {5'd0,5'd0}) begin
        case ({can_move_up[now_position[4:0]][now_position[9:5]],can_move_down[now_position[4:0]][now_position[9:5]],can_move_left[now_position[4:0]][now_position[9:5]],can_move_right[now_position[4:0]][now_position[9:5]]})
            4'b1000: direction = up;
            4'b0100: direction = down;
            4'b0010: direction = left;
            4'b0001: direction = right;
            default: direction = right;
        endcase
    end
    else begin
        case (last_out)
            right: begin
                case ({can_move_up[now_position[4:0]][now_position[9:5]],can_move_down[now_position[4:0]][now_position[9:5]],can_move_right[now_position[4:0]][now_position[9:5]]})
                    3'b100: direction = up;
                    3'b010: direction = down;
                    3'b001: direction = right;
                    default: direction = right;
                endcase
            end
            down: begin
                case ({can_move_down[now_position[4:0]][now_position[9:5]],can_move_left[now_position[4:0]][now_position[9:5]],can_move_right[now_position[4:0]][now_position[9:5]]})
                    3'b100:  direction = down;
                    3'b010:  direction = left;
                    3'b001:  direction = right;
                    default: direction = up;
                endcase
            end
            left: begin
                case ({can_move_up[now_position[4:0]][now_position[9:5]],can_move_down[now_position[4:0]][now_position[9:5]],can_move_left[now_position[4:0]][now_position[9:5]]})
                    3'b100:  direction = up;
                    3'b010:  direction = down;
                    3'b001:  direction = left;
                    default: direction = right;
                endcase
            end
            up: begin
                case ({can_move_left[now_position[4:0]][now_position[9:5]],can_move_up[now_position[4:0]][now_position[9:5]],can_move_right[now_position[4:0]][now_position[9:5]]})
                    3'b100:  direction = left;
                    3'b010:  direction = up;
                    3'b001:  direction = right;
                    default: direction = down;
                endcase
            end
        endcase
    end
end

always@(*)begin
    for (i=0;i<17;i=i+1) begin
        for (j=0;j<17;j=j+1) begin
            if_same[i][j] = maze_change[i][j] ^ maze[i+1][j+1];
        end
    end
end

always@(*)begin
    for (i=0;i<17;i=i+1) begin
        if_output_state[i] = (|if_same[i]);
    end
end

always@(*)begin
    for (i=0;i<17;i=i+1) begin
        for (j=0;j<17;j=j+1) begin
            if ((i == 0 && j == 0) || (i == 16 && j == 16))
                maze_change[i][j] = 1'b1;
            else begin
                casez ({maze[i+1][j+1],can_move_up[i][j],can_move_down[i][j],can_move_left[i][j],can_move_right[i][j]})
                    5'b0zzzz: maze_change[i][j] = 1'b0;
                    5'b11000: maze_change[i][j] = 1'b0;
                    5'b10100: maze_change[i][j] = 1'b0;
                    5'b10010: maze_change[i][j] = 1'b0;
                    5'b10001: maze_change[i][j] = 1'b0;
                    5'b10000: maze_change[i][j] = 1'b0;
                    default: maze_change[i][j] = 1'b1;
                endcase
            end
        end
    end
end

always@(*)begin
    for (i=0;i<17;i=i+1) begin
        for (j=0;j<17;j=j+1) begin
            can_move_up[i][j] = maze[i][j+1];
        end
    end
end
always@(*)begin
    for (i=0;i<17;i=i+1) begin
        for (j=0;j<17;j=j+1) begin
            can_move_down[i][j] = maze[i+2][j+1];
        end
    end
end
always@(*)begin
    for (i=0;i<17;i=i+1) begin
        for (j=0;j<17;j=j+1) begin
            can_move_right[i][j] = maze[i+1][j+2];
        end
    end
end
always@(*)begin
    for (i=0;i<17;i=i+1) begin
        for (j=0;j<17;j=j+1) begin
            can_move_left[i][j] = maze[i+1][j];
        end
    end
end

//===================== FSM ========================
//===================== state , next_state =========

always@(posedge clk or negedge rst_n)
begin
    if (~rst_n)
        state <= idle;
    else
        state <= next_state;
end

always@(*)
begin
    case (state)
        idle:
            next_state = (in_valid) ? input_state : idle;
        input_state:
            next_state = (in_valid) ? input_state : compute_state;
        compute_state:
            next_state = (|if_output_state) ? compute_state : output_state;
        output_state:
            next_state = (now_position == {5'd16,5'd16}) ? idle : output_state;
    endcase
end

//========================= 地圖存取 ===================================
//========================= maze , row , column =======================

always@(posedge clk or negedge rst_n)
begin
    if (~rst_n)
    begin
        for(i=0;i<19;i=i+1)
        begin
            maze[i] <= 19'd0;
        end
    end
    else
    begin
        case (next_state)
            idle:
            begin
                for(i=1;i<19;i=i+1)
                begin
                    maze[i] <= 19'd0;
                end
            end
            input_state:
                maze[row][column] <= in;
            compute_state:
                for(i=0;i<17;i=i+1)begin
                    for(j=0;j<17;j=j+1)begin
                    maze[i+1][j+1] <= maze_change[i][j];
                    end
                end
            output_state:
            begin
                for(i=0;i<17;i=i+1)
                begin
                    maze[i] <= maze[i];
                end
            end
        endcase
    end
end

always@(posedge clk or negedge rst_n)
begin
    if (~rst_n)
        row <= 5'd1;
    else
    begin
        if (next_state == input_state)
            row <= (column == 5'd17) ? row + 5'd1 : row;
        else
            row <= 5'd1;
    end
end

always@(posedge clk or negedge rst_n)
begin
    if (~rst_n)
        column <= 5'd1;
    else
    begin
        if (next_state == input_state)
            column <= (column == 5'd17) ? 5'd1 : column + 5'd1;
        else
            column <= 5'd1;
    end
end

//=====================


endmodule
