module KT( clk, rst_n, in_valid, in_x, in_y, move_num, priority_num, out_valid, out_x, out_y, move_out);
input clk,rst_n;
input in_valid;
input [2:0] in_x,in_y;
input [4:0] move_num;
input [2:0] priority_num;
output reg out_valid;
output reg [2:0] out_x,out_y;
output reg [4:0] move_out;

integer i;

parameter yx0 = 6'b000000, yx1 = 6'b001000, yx2 = 6'b010000, yx3 = 6'b011000, yx4 = 6'b100000;
parameter yx5 = 6'b000001, yx6 = 6'b001001, yx7 = 6'b010001, yx8 = 6'b011001, yx9 = 6'b100001;
parameter yx10 = 6'b000010, yx11 = 6'b001010, yx12 = 6'b010010, yx13 = 6'b011010, yx14 = 6'b100010;
parameter yx15 = 6'b000011, yx16 = 6'b001011, yx17 = 6'b010011, yx18 = 6'b011011, yx19 = 6'b100011;
parameter yx20 = 6'b000100, yx21 = 6'b001100, yx22 = 6'b010100, yx23 = 6'b011100, yx24 = 6'b100100;

parameter idle = 2'd0, input_state = 2'd1, compute_state = 2'd2, output_state = 2'd3;

wire [2:0] x_plus_1,x_plus_2,x_minus_1,x_minus_2,y_plus_1,y_plus_2,y_minus_1,y_minus_2;
wire [5:0] move_position [7:0];
reg next_step;
reg [4:0] step;
reg [4:0] step_order [24:0];
reg [7:0] can_move,moveable,choose_move;
reg [1:0] state,next_state;
reg [4:0] move_num_buf;
reg [2:0] priority_num_buf;
reg [5:0] now_position;
reg [5:0] next_position;
reg [5:0] output_position;
reg [7:0] direction [24:0];
reg [4:0] counter;
reg [24:0] ocupied_reg;
reg [7:0] if_ocupied;

//=============== 紀錄各個座標對應第幾步 ===========================
//=============== next_step, step , step_order =================== 

always@(*)begin
    case (next_state)
        idle: next_step = 1'b1;
        input_state: next_step = 1'b1;
        compute_state: next_step = (|can_move) ? 1'b1 : 1'b0;
        output_state: next_step = 1'b1;
    endcase
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        step <= 5'd1;
    else begin
        case(next_state)
            idle: step <= 5'd1;
            input_state: step <= step + 5'd1;
            compute_state: step <= (next_step) ? step + 5'd1 : step - 5'd1;
            output_state: step <= step;
        endcase
    end
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)begin
        for (i=0;i<25;i=i+1)begin
            step_order[i] <= 5'b11111;
        end
    end
    else begin
        case (next_state) 
            idle: begin
                for (i=0;i<25;i=i+1)begin
                    step_order[i] <= 5'b11111;
                end
            end
            input_state: begin
                case ({in_y,in_x})
                    yx0: step_order[0] <= step;
                    yx1: step_order[1] <= step;
                    yx2: step_order[2] <= step;
                    yx3: step_order[3] <= step;
                    yx4: step_order[4] <= step;
                    yx5: step_order[5] <= step;
                    yx6: step_order[6] <= step;
                    yx7: step_order[7] <= step;
                    yx8: step_order[8] <= step;
                    yx9: step_order[9] <= step;
                    yx10: step_order[10] <= step;
                    yx11: step_order[11] <= step;
                    yx12: step_order[12] <= step;
                    yx13: step_order[13] <= step;
                    yx14: step_order[14] <= step;
                    yx15: step_order[15] <= step;
                    yx16: step_order[16] <= step;
                    yx17: step_order[17] <= step;
                    yx18: step_order[18] <= step;
                    yx19: step_order[19] <= step;
                    yx20: step_order[20] <= step;
                    yx21: step_order[21] <= step;
                    yx22: step_order[22] <= step;
                    yx23: step_order[23] <= step;
                    yx24: step_order[24] <= step;
                    default:begin
                        for (i=0;i<25;i=i+1)begin
                            step_order[i] <= step_order[i];
                        end
                    end
                endcase
            end
            compute_state: begin
                if (|can_move)begin
                    case (next_position)
                        yx0: step_order[0] <= step;
                        yx1: step_order[1] <= step;
                        yx2: step_order[2] <= step;
                        yx3: step_order[3] <= step;
                        yx4: step_order[4] <= step;
                        yx5: step_order[5] <= step;
                        yx6: step_order[6] <= step;
                        yx7: step_order[7] <= step;
                        yx8: step_order[8] <= step;
                        yx9: step_order[9] <= step;
                        yx10: step_order[10] <= step;
                        yx11: step_order[11] <= step;
                        yx12: step_order[12] <= step;
                        yx13: step_order[13] <= step;
                        yx14: step_order[14] <= step;
                        yx15: step_order[15] <= step;
                        yx16: step_order[16] <= step;
                        yx17: step_order[17] <= step;
                        yx18: step_order[18] <= step;
                        yx19: step_order[19] <= step;
                        yx20: step_order[20] <= step;
                        yx21: step_order[21] <= step;
                        yx22: step_order[22] <= step;
                        yx23: step_order[23] <= step;
                        yx24: step_order[24] <= step;
                        default:begin
                            for (i=0;i<25;i=i+1)begin
                                step_order[i] <= step_order[i];
                            end
                        end
                    endcase
                end
                else begin
                    for (i=0;i<25;i=i+1)begin
                        step_order[i] <= (step_order[i] == step - 5'd1) ? 5'b11111 : step_order[i];
                    end
                end
            end
            output_state: begin
                if (state == compute_state)begin
                    case (next_position)
                        yx0: step_order[0] <= step;
                        yx1: step_order[1] <= step;
                        yx2: step_order[2] <= step;
                        yx3: step_order[3] <= step;
                        yx4: step_order[4] <= step;
                        yx5: step_order[5] <= step;
                        yx6: step_order[6] <= step;
                        yx7: step_order[7] <= step;
                        yx8: step_order[8] <= step;
                        yx9: step_order[9] <= step;
                        yx10: step_order[10] <= step;
                        yx11: step_order[11] <= step;
                        yx12: step_order[12] <= step;
                        yx13: step_order[13] <= step;
                        yx14: step_order[14] <= step;
                        yx15: step_order[15] <= step;
                        yx16: step_order[16] <= step;
                        yx17: step_order[17] <= step;
                        yx18: step_order[18] <= step;
                        yx19: step_order[19] <= step;
                        yx20: step_order[20] <= step;
                        yx21: step_order[21] <= step;
                        yx22: step_order[22] <= step;
                        yx23: step_order[23] <= step;
                        yx24: step_order[24] <= step;
                        default:begin
                            for (i=0;i<25;i=i+1)begin
                                step_order[i] <= step_order[i];
                            end
                        end
                    endcase
                end
                else begin
                    for (i=0;i<25;i=i+1)begin
                        step_order[i] <= step_order[i];
                    end
                end
            end
        endcase
    end
end


//==================FSM==================================
//================== state , next_state =================

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        state <= idle;
    else
        state <= next_state;
end

always@(*)begin
    case (state)
        idle: next_state = (in_valid) ? input_state : idle;
        input_state: next_state = (in_valid) ? input_state : compute_state;
        compute_state: next_state = (step == 5'd25 && (|can_move)) ? output_state : compute_state;
        output_state : next_state = (counter == 5'd26) ? idle : output_state;
    endcase
end

//==================signal buffer===================================
//============= move_num_buf , priority_num_buf ====================

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        move_num_buf <= 5'd0;
    else if (state == idle && next_state == input_state)
        move_num_buf <= move_num;
    else
        move_num_buf <= move_num_buf;
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        priority_num_buf <= 3'd0;
    else if (state == idle && next_state == input_state)
        priority_num_buf <= priority_num;
    else
        priority_num_buf <= priority_num_buf;
end

//=====================compute================================================
//============ x_plus_1 , x_plus_2 , x_minus_1 , x_minus_2 ===================
//============ y_plus_1 , y_plus_2 , y_minus_1 , y_minus_2 ===================
//============ move_position , direction , can_move , ocupied_reg ============
//============ if_ocupied , choose move , moveable ===========================

assign x_plus_1 = now_position[2:0] + 3'd1;
assign x_plus_2 = now_position[2:0] + 3'd2;
assign x_minus_1 = now_position[2:0] - 3'd1;
assign x_minus_2 = now_position[2:0] - 3'd2;
assign y_plus_1 = now_position[5:3] + 3'd1;
assign y_plus_2 = now_position[5:3] + 3'd2;
assign y_minus_1 = now_position[5:3] - 3'd1;
assign y_minus_2 = now_position[5:3] - 3'd2;

assign move_position[0] = {y_plus_2,x_minus_1};
assign move_position[1] = {y_plus_2,x_plus_1};
assign move_position[2] = {y_plus_1,x_plus_2};
assign move_position[3] = {y_minus_1,x_plus_2};
assign move_position[4] = {y_minus_2,x_plus_1};
assign move_position[5] = {y_minus_2,x_minus_1};
assign move_position[6] = {y_minus_1,x_minus_2};
assign move_position[7] = {y_plus_1,x_minus_2};

always@(*)begin
    for(i=0;i<8;i=i+1)begin
        case (move_position[i])
            yx0:  if_ocupied[i] = ocupied_reg[0];
            yx1:  if_ocupied[i] = ocupied_reg[1];
            yx2:  if_ocupied[i] = ocupied_reg[2];
            yx3:  if_ocupied[i] = ocupied_reg[3];
            yx4:  if_ocupied[i] = ocupied_reg[4];
            yx5:  if_ocupied[i] = ocupied_reg[5];
            yx6:  if_ocupied[i] = ocupied_reg[6];
            yx7:  if_ocupied[i] = ocupied_reg[7];
            yx8:  if_ocupied[i] = ocupied_reg[8];
            yx9:  if_ocupied[i] = ocupied_reg[9];
            yx10: if_ocupied[i] = ocupied_reg[10];
            yx11: if_ocupied[i] = ocupied_reg[11];
            yx12: if_ocupied[i] = ocupied_reg[12];
            yx13: if_ocupied[i] = ocupied_reg[13];
            yx14: if_ocupied[i] = ocupied_reg[14];
            yx15: if_ocupied[i] = ocupied_reg[15];
            yx16: if_ocupied[i] = ocupied_reg[16];
            yx17: if_ocupied[i] = ocupied_reg[17];
            yx18: if_ocupied[i] = ocupied_reg[18];
            yx19: if_ocupied[i] = ocupied_reg[19];
            yx20: if_ocupied[i] = ocupied_reg[20];
            yx21: if_ocupied[i] = ocupied_reg[21];
            yx22: if_ocupied[i] = ocupied_reg[22];
            yx23: if_ocupied[i] = ocupied_reg[23];
            yx24: if_ocupied[i] = ocupied_reg[24];
            default: if_ocupied[i] = 1'b0; 
        endcase
    end
end

always @(posedge clk or negedge rst_n) begin 
    if(~rst_n) begin
        for(i=0;i<25;i=i+1)begin
            direction[i] <= 8'b11111111;
        end
    end
    else begin
        case (next_state)
            idle: begin
                for(i=0;i<25;i=i+1)begin
                    direction[i] <= 8'b11111111;
                end
            end
            input_state: begin
                for(i=0;i<25;i=i+1)begin
                    direction[i] <= direction[i];
                end
            end
            compute_state: begin
                if (|can_move)
                    direction[step - 5'd1] <= can_move & (~(choose_move));
                else
                    direction[step - 5'd1] <= 8'b11111111;
            end
            output_state: begin
                for(i=0;i<25;i=i+1)begin
                    direction[i] <= direction[i];
                end
            end
        endcase
    end
end

always@(*) begin
    case (priority_num_buf)
        3'd0: begin
            casez (can_move)
                8'bzzzzzzz1: choose_move <= 8'b00000001;
                8'bzzzzzz10: choose_move <= 8'b00000010;
                8'bzzzzz100: choose_move <= 8'b00000100;
                8'bzzzz1000: choose_move <= 8'b00001000;
                8'bzzz10000: choose_move <= 8'b00010000;
                8'bzz100000: choose_move <= 8'b00100000;
                8'bz1000000: choose_move <= 8'b01000000;
                8'b10000000: choose_move <= 8'b10000000;
                default:     choose_move <= 8'd0;
            endcase
        end
        3'd1: begin
            casez (can_move)
                8'bzzzzzz1z: choose_move <= 8'b00000010;
                8'bzzzzz10z: choose_move <= 8'b00000100;
                8'bzzzz100z: choose_move <= 8'b00001000;
                8'bzzz1000z: choose_move <= 8'b00010000;
                8'bzz10000z: choose_move <= 8'b00100000;
                8'bz100000z: choose_move <= 8'b01000000;
                8'b1000000z: choose_move <= 8'b10000000;
                8'b00000001: choose_move <= 8'b00000001;
                default:     choose_move <= 8'd0;
            endcase
        end
        3'd2: begin
            casez (can_move)
                8'bzzzzz1zz: choose_move <= 8'b00000100;
                8'bzzzz10zz: choose_move <= 8'b00001000;
                8'bzzz100zz: choose_move <= 8'b00010000;
                8'bzz1000zz: choose_move <= 8'b00100000;
                8'bz10000zz: choose_move <= 8'b01000000;
                8'b100000zz: choose_move <= 8'b10000000;
                8'b000000z1: choose_move <= 8'b00000001;
                8'b00000010: choose_move <= 8'b00000010;
                default:     choose_move <= 8'd0;
            endcase
        end
        3'd3: begin
            casez (can_move)
                8'bzzzz1zzz: choose_move <= 8'b00001000;
                8'bzzz10zzz: choose_move <= 8'b00010000;
                8'bzz100zzz: choose_move <= 8'b00100000;
                8'bz1000zzz: choose_move <= 8'b01000000;
                8'b10000zzz: choose_move <= 8'b10000000;
                8'b00000zz1: choose_move <= 8'b00000001;
                8'b00000z10: choose_move <= 8'b00000010;
                8'b00000100: choose_move <= 8'b00000100;
                default:     choose_move <= 8'd0;
            endcase
        end
        3'd4: begin
            casez (can_move)
                8'bzzz1zzzz: choose_move <= 8'b00010000;
                8'bzz10zzzz: choose_move <= 8'b00100000;
                8'bz100zzzz: choose_move <= 8'b01000000;
                8'b1000zzzz: choose_move <= 8'b10000000;
                8'b0000zzz1: choose_move <= 8'b00000001;
                8'b0000zz10: choose_move <= 8'b00000010;
                8'b0000z100: choose_move <= 8'b00000100;
                8'b00001000: choose_move <= 8'b00001000;
                default:     choose_move <= 8'd0;
            endcase
        end
        3'd5: begin
            casez (can_move)
                8'bzz1zzzzz: choose_move <= 8'b00100000;
                8'bz10zzzzz: choose_move <= 8'b01000000;
                8'b100zzzzz: choose_move <= 8'b10000000;
                8'b000zzzz1: choose_move <= 8'b00000001;
                8'b000zzz10: choose_move <= 8'b00000010;
                8'b000zz100: choose_move <= 8'b00000100;
                8'b000z1000: choose_move <= 8'b00001000;
                8'b00010000: choose_move <= 8'b00010000;
                default:     choose_move <= 8'd0;
            endcase
        end
        3'd6: begin
            casez (can_move)
                8'bz1zzzzzz: choose_move <= 8'b01000000;
                8'b10zzzzzz: choose_move <= 8'b10000000;
                8'b00zzzzz1: choose_move <= 8'b00000001;
                8'b00zzzz10: choose_move <= 8'b00000010;
                8'b00zzz100: choose_move <= 8'b00000100;
                8'b00zz1000: choose_move <= 8'b00001000;
                8'b00z10000: choose_move <= 8'b00010000;
                8'b00100000: choose_move <= 8'b00100000;
                default:     choose_move <= 8'd0;
            endcase
        end
        3'd7: begin
            casez (can_move)
                8'b1zzzzzzz: choose_move <= 8'b10000000;
                8'b0zzzzzz1: choose_move <= 8'b00000001;
                8'b0zzzzz10: choose_move <= 8'b00000010;
                8'b0zzzz100: choose_move <= 8'b00000100;
                8'b0zzz1000: choose_move <= 8'b00001000;
                8'b0zz10000: choose_move <= 8'b00010000;
                8'b0z100000: choose_move <= 8'b00100000;
                8'b01000000: choose_move <= 8'b01000000;
                default:     choose_move <= 8'd0;
            endcase
        end
        default: choose_move <= 8'd0;
    endcase
end

always@(*) begin
    for(i=0;i<8;i=i+1)begin
        moveable[i] = (move_position[i][5:3] < 3'd5 && move_position[i][2:0] < 3'd5 && ~if_ocupied[i]) ? 1'b1 : 1'b0;
    end
end

always@(*)begin
    can_move = moveable & direction[step - 5'd1];
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        ocupied_reg <= 24'd0;
    else begin
        case (next_state)
            idle: ocupied_reg <= 24'd0;
            input_state: begin
                case (now_position)
                    yx0:  ocupied_reg[0]  <= 1'b1;
                    yx1:  ocupied_reg[1]  <= 1'b1;
                    yx2:  ocupied_reg[2]  <= 1'b1;
                    yx3:  ocupied_reg[3]  <= 1'b1;
                    yx4:  ocupied_reg[4]  <= 1'b1;
                    yx5:  ocupied_reg[5]  <= 1'b1;
                    yx6:  ocupied_reg[6]  <= 1'b1;
                    yx7:  ocupied_reg[7]  <= 1'b1;
                    yx8:  ocupied_reg[8]  <= 1'b1;
                    yx9:  ocupied_reg[9]  <= 1'b1;
                    yx10: ocupied_reg[10] <= 1'b1;
                    yx11: ocupied_reg[11] <= 1'b1;
                    yx12: ocupied_reg[12] <= 1'b1;
                    yx13: ocupied_reg[13] <= 1'b1;
                    yx14: ocupied_reg[14] <= 1'b1;
                    yx15: ocupied_reg[15] <= 1'b1;
                    yx16: ocupied_reg[16] <= 1'b1;
                    yx17: ocupied_reg[17] <= 1'b1;
                    yx18: ocupied_reg[18] <= 1'b1;
                    yx19: ocupied_reg[19] <= 1'b1;
                    yx20: ocupied_reg[20] <= 1'b1;
                    yx21: ocupied_reg[21] <= 1'b1;
                    yx22: ocupied_reg[22] <= 1'b1;
                    yx23: ocupied_reg[23] <= 1'b1;
                    yx24: ocupied_reg[24] <= 1'b1;
                    default: ocupied_reg <= ocupied_reg;
                endcase
            end
            compute_state: begin
                if (|can_move)begin
                    case (now_position)
                        yx0:  ocupied_reg[0]  <= 1'b1;
                        yx1:  ocupied_reg[1]  <= 1'b1;
                        yx2:  ocupied_reg[2]  <= 1'b1;
                        yx3:  ocupied_reg[3]  <= 1'b1;
                        yx4:  ocupied_reg[4]  <= 1'b1;
                        yx5:  ocupied_reg[5]  <= 1'b1;
                        yx6:  ocupied_reg[6]  <= 1'b1;
                        yx7:  ocupied_reg[7]  <= 1'b1;
                        yx8:  ocupied_reg[8]  <= 1'b1;
                        yx9:  ocupied_reg[9]  <= 1'b1;
                        yx10: ocupied_reg[10] <= 1'b1;
                        yx11: ocupied_reg[11] <= 1'b1;
                        yx12: ocupied_reg[12] <= 1'b1;
                        yx13: ocupied_reg[13] <= 1'b1;
                        yx14: ocupied_reg[14] <= 1'b1;
                        yx15: ocupied_reg[15] <= 1'b1;
                        yx16: ocupied_reg[16] <= 1'b1;
                        yx17: ocupied_reg[17] <= 1'b1;
                        yx18: ocupied_reg[18] <= 1'b1;
                        yx19: ocupied_reg[19] <= 1'b1;
                        yx20: ocupied_reg[20] <= 1'b1;
                        yx21: ocupied_reg[21] <= 1'b1;
                        yx22: ocupied_reg[22] <= 1'b1;
                        yx23: ocupied_reg[23] <= 1'b1;
                        yx24: ocupied_reg[24] <= 1'b1;
                        default: ocupied_reg <= ocupied_reg;
                    endcase
                end
                else begin
                    case (now_position)
                        yx0:  ocupied_reg[0]  <= 1'b0;
                        yx1:  ocupied_reg[1]  <= 1'b0;
                        yx2:  ocupied_reg[2]  <= 1'b0;
                        yx3:  ocupied_reg[3]  <= 1'b0;
                        yx4:  ocupied_reg[4]  <= 1'b0;
                        yx5:  ocupied_reg[5]  <= 1'b0;
                        yx6:  ocupied_reg[6]  <= 1'b0;
                        yx7:  ocupied_reg[7]  <= 1'b0;
                        yx8:  ocupied_reg[8]  <= 1'b0;
                        yx9:  ocupied_reg[9]  <= 1'b0;
                        yx10: ocupied_reg[10] <= 1'b0;
                        yx11: ocupied_reg[11] <= 1'b0;
                        yx12: ocupied_reg[12] <= 1'b0;
                        yx13: ocupied_reg[13] <= 1'b0;
                        yx14: ocupied_reg[14] <= 1'b0;
                        yx15: ocupied_reg[15] <= 1'b0;
                        yx16: ocupied_reg[16] <= 1'b0;
                        yx17: ocupied_reg[17] <= 1'b0;
                        yx18: ocupied_reg[18] <= 1'b0;
                        yx19: ocupied_reg[19] <= 1'b0;
                        yx20: ocupied_reg[20] <= 1'b0;
                        yx21: ocupied_reg[21] <= 1'b0;
                        yx22: ocupied_reg[22] <= 1'b0;
                        yx23: ocupied_reg[23] <= 1'b0;
                        yx24: ocupied_reg[24] <= 1'b0;
                        default: ocupied_reg <= ocupied_reg;
                    endcase
                end
            end
            output_state: begin
                if (state == compute_state)begin
                    case (next_position)
                        yx0:  ocupied_reg[0]  <= 1'b1;
                        yx1:  ocupied_reg[1]  <= 1'b1;
                        yx2:  ocupied_reg[2]  <= 1'b1;
                        yx3:  ocupied_reg[3]  <= 1'b1;
                        yx4:  ocupied_reg[4]  <= 1'b1;
                        yx5:  ocupied_reg[5]  <= 1'b1;
                        yx6:  ocupied_reg[6]  <= 1'b1;
                        yx7:  ocupied_reg[7]  <= 1'b1;
                        yx8:  ocupied_reg[8]  <= 1'b1;
                        yx9:  ocupied_reg[9]  <= 1'b1;
                        yx10: ocupied_reg[10] <= 1'b1;
                        yx11: ocupied_reg[11] <= 1'b1;
                        yx12: ocupied_reg[12] <= 1'b1;
                        yx13: ocupied_reg[13] <= 1'b1;
                        yx14: ocupied_reg[14] <= 1'b1;
                        yx15: ocupied_reg[15] <= 1'b1;
                        yx16: ocupied_reg[16] <= 1'b1;
                        yx17: ocupied_reg[17] <= 1'b1;
                        yx18: ocupied_reg[18] <= 1'b1;
                        yx19: ocupied_reg[19] <= 1'b1;
                        yx20: ocupied_reg[20] <= 1'b1;
                        yx21: ocupied_reg[21] <= 1'b1;
                        yx22: ocupied_reg[22] <= 1'b1;
                        yx23: ocupied_reg[23] <= 1'b1;
                        yx24: ocupied_reg[24] <= 1'b1;
                        default: ocupied_reg <= ocupied_reg;
                    endcase
                end
                else 
                    ocupied_reg <= ocupied_reg;
            end
        endcase
    end
end

//==================== 位置計算 =================================================================
//==================== now_position , next_position , output_position , counter ===============

always@(*)begin
    if (step_order[0] == (step - 5'd1))
        now_position = yx0;
    else if (step_order[1] == (step - 5'd1))
        now_position = yx1;
    else if (step_order[2] == (step - 5'd1))
        now_position = yx2;
    else if (step_order[3] == (step - 5'd1))
        now_position = yx3;
    else if (step_order[4] == (step - 5'd1))
        now_position = yx4;
    else if (step_order[5] == (step - 5'd1))
        now_position = yx5;
    else if (step_order[6] == (step - 5'd1))
        now_position = yx6;
    else if (step_order[7] == (step - 5'd1))
        now_position = yx7;
    else if (step_order[8] == (step - 5'd1))
        now_position = yx8;
    else if (step_order[9] == (step - 5'd1))
        now_position = yx9;
    else if (step_order[10] == (step - 5'd1))
        now_position = yx10;
    else if (step_order[11] == (step - 5'd1))
        now_position = yx11;
    else if (step_order[12] == (step - 5'd1))
        now_position = yx12;
    else if (step_order[13] == (step - 5'd1))
        now_position = yx13;
    else if (step_order[14] == (step - 5'd1))
        now_position = yx14;
    else if (step_order[15] == (step - 5'd1))
        now_position = yx15;
    else if (step_order[16] == (step - 5'd1))
        now_position = yx16;
    else if (step_order[17] == (step - 5'd1))
        now_position = yx17;
    else if (step_order[18] == (step - 5'd1))
        now_position = yx18;
    else if (step_order[19] == (step - 5'd1))
        now_position = yx19;
    else if (step_order[20] == (step - 5'd1))
        now_position = yx20;
    else if (step_order[21] == (step - 5'd1))
        now_position = yx21;
    else if (step_order[22] == (step - 5'd1))
        now_position = yx22;
    else if (step_order[23] == (step - 5'd1))
        now_position = yx23;
    else if (step_order[24] == (step - 5'd1))
        now_position = yx24;
    else
        now_position = 6'b111111;
end

always@(*) begin
    case (priority_num_buf)
        3'd0: begin
            casez (can_move)
                8'bzzzzzzz1: next_position = move_position[0];
                8'bzzzzzz10: next_position = move_position[1];
                8'bzzzzz100: next_position = move_position[2];
                8'bzzzz1000: next_position = move_position[3];
                8'bzzz10000: next_position = move_position[4];
                8'bzz100000: next_position = move_position[5];
                8'bz1000000: next_position = move_position[6];
                8'b10000000: next_position = move_position[7];
                default: next_position = 6'b111111;
            endcase
        end
        3'd1: begin
            casez (can_move)
                8'bzzzzzz1z: next_position = move_position[1];
                8'bzzzzz10z: next_position = move_position[2];
                8'bzzzz100z: next_position = move_position[3];
                8'bzzz1000z: next_position = move_position[4];
                8'bzz10000z: next_position = move_position[5];
                8'bz100000z: next_position = move_position[6];
                8'b1000000z: next_position = move_position[7];
                8'b00000001: next_position = move_position[0];
                default: next_position = 6'b111111;
            endcase
        end
        3'd2: begin
            casez (can_move)
                8'bzzzzz1zz: next_position = move_position[2];
                8'bzzzz10zz: next_position = move_position[3];
                8'bzzz100zz: next_position = move_position[4];
                8'bzz1000zz: next_position = move_position[5];
                8'bz10000zz: next_position = move_position[6];
                8'b100000zz: next_position = move_position[7];
                8'b000000z1: next_position = move_position[0];
                8'b00000010: next_position = move_position[1];
                default: next_position = 6'b111111;
            endcase
        end
        3'd3: begin
            casez (can_move)
                8'bzzzz1zzz: next_position = move_position[3];
                8'bzzz10zzz: next_position = move_position[4];
                8'bzz100zzz: next_position = move_position[5];
                8'bz1000zzz: next_position = move_position[6];
                8'b10000zzz: next_position = move_position[7];
                8'b00000zz1: next_position = move_position[0];
                8'b00000z10: next_position = move_position[1];
                8'b00000100: next_position = move_position[2];
                default: next_position = 6'b111111;
            endcase
        end
        3'd4: begin
            casez (can_move)
                8'bzzz1zzzz: next_position = move_position[4];
                8'bzz10zzzz: next_position = move_position[5];
                8'bz100zzzz: next_position = move_position[6];
                8'b1000zzzz: next_position = move_position[7];
                8'b0000zzz1: next_position = move_position[0];
                8'b0000zz10: next_position = move_position[1];
                8'b0000z100: next_position = move_position[2];
                8'b00001000: next_position = move_position[3];
                default: next_position = 6'b111111;
            endcase
        end
        3'd5: begin
            casez (can_move)
                8'bzz1zzzzz: next_position = move_position[5];
                8'bz10zzzzz: next_position = move_position[6];
                8'b100zzzzz: next_position = move_position[7];
                8'b000zzzz1: next_position = move_position[0];
                8'b000zzz10: next_position = move_position[1];
                8'b000zz100: next_position = move_position[2];
                8'b000z1000: next_position = move_position[3];
                8'b00010000: next_position = move_position[4];
                default: next_position = 6'b111111;
            endcase
        end
        3'd6: begin
            casez (can_move)
                8'bz1zzzzzz: next_position = move_position[6];
                8'b10zzzzzz: next_position = move_position[7];
                8'b00zzzzz1: next_position = move_position[0];
                8'b00zzzz10: next_position = move_position[1];
                8'b00zzz100: next_position = move_position[2];
                8'b00zz1000: next_position = move_position[3];
                8'b00z10000: next_position = move_position[4];
                8'b00100000: next_position = move_position[5];
                default: next_position = 6'b111111;
            endcase
        end
        3'd7: begin
            casez (can_move)
                8'b1zzzzzzz: next_position = move_position[7];
                8'b0zzzzzz1: next_position = move_position[0];
                8'b0zzzzz10: next_position = move_position[1];
                8'b0zzzz100: next_position = move_position[2];
                8'b0zzz1000: next_position = move_position[3];
                8'b0zz10000: next_position = move_position[4];
                8'b0z100000: next_position = move_position[5];
                8'b01000000: next_position = move_position[6];
                default: next_position = 6'b111111;
            endcase
        end
        default: next_position = 6'b111111;
    endcase
end

always@(*)begin
    if (step_order[0] == counter)
        output_position = yx0;
    else if (step_order[1] == counter)
        output_position = yx1;
    else if (step_order[2] == counter)
        output_position = yx2;
    else if (step_order[3] == counter)
        output_position = yx3;
    else if (step_order[4] == counter)
        output_position = yx4;
    else if (step_order[5] == counter)
        output_position = yx5;
    else if (step_order[6] == counter)
        output_position = yx6;
    else if (step_order[7] == counter)
        output_position = yx7;
    else if (step_order[8] == counter)
        output_position = yx8;
    else if (step_order[9] == counter)
        output_position = yx9;
    else if (step_order[10] == counter)
        output_position = yx10;
    else if (step_order[11] == counter)
        output_position = yx11;
    else if (step_order[12] == counter)
        output_position = yx12;
    else if (step_order[13] == counter)
        output_position = yx13;
    else if (step_order[14] == counter)
        output_position = yx14;
    else if (step_order[15] == counter)
        output_position = yx15;
    else if (step_order[16] == counter)
        output_position = yx16;
    else if (step_order[17] == counter)
        output_position = yx17;
    else if (step_order[18] == counter)
        output_position = yx18;
    else if (step_order[19] == counter)
        output_position = yx19;
    else if (step_order[20] == counter)
        output_position = yx20;
    else if (step_order[21] == counter)
        output_position = yx21;
    else if (step_order[22] == counter)
        output_position = yx22;
    else if (step_order[23] == counter)
        output_position = yx23;
    else if (step_order[24] == counter)
        output_position = yx24;
    else
        output_position = 6'b111111;
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        counter <= 5'd1;
    else if (next_state == idle)
        counter <= 5'd1;
    else if (state == output_state)
        counter <= counter + 5'd1;
    else
        counter <= counter;
end

//================= output signal ==================================
//================= out_valid , out_x , out_y , move_out ===========

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        out_valid <= 1'b0;
    else begin
        if (move_out == 5'd25)
            out_valid <= 1'b0;
        else
            out_valid <= (state == output_state) ? 1'b1 : 1'b0;
    end
        
end

always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        out_x <= 3'd0;
        out_y <= 3'd0;
    end 
    else
        {out_y,out_x} <= output_position;
end

always@(posedge clk or negedge rst_n) begin
    if (~rst_n)
        move_out <= 5'd0;
    else
        move_out <= counter;
end

endmodule