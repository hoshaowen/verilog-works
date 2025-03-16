module SMC(mode, W_0, V_GS_0, V_DS_0, W_1, V_GS_1, V_DS_1, W_2, V_GS_2, V_DS_2, W_3, V_GS_3, V_DS_3, W_4, V_GS_4, V_DS_4, W_5, V_GS_5, V_DS_5, out_n);
input [2:0] W_0, V_GS_0, V_DS_0;
input [2:0] W_1, V_GS_1, V_DS_1;
input [2:0] W_2, V_GS_2, V_DS_2;
input [2:0] W_3, V_GS_3, V_DS_3;
input [2:0] W_4, V_GS_4, V_DS_4;
input [2:0] W_5, V_GS_5, V_DS_5;
input [1:0] mode;
output reg [9:0] out_n;

parameter Vth = 3'd1,Kn_inverse = 2'd3;
wire tri_or_sat0 ,tri_or_sat1 ,tri_or_sat2 ,tri_or_sat3 ,tri_or_sat4, tri_or_sat5; //true: triode , false: saturation
wire [9:0] id0,id1,id2,id3,id4,id5;
wire [9:0] gm0,gm1,gm2,gm3,gm4,gm5;
wire [9:0] n0,n1,n2,n3,n4,n5;
wire [9:0] bigcompare0,bigcompare1,bigcompare2,bigcompare3,bigcompare4;
wire [9:0] smallcompare0,smallcompare1,smallcompare2,smallcompare3,smallcompare4;
reg [9:0] sort0,sort1,sort2,sort3,sort4,sort5;
reg [9:0] remain0,remain1,remain2,remain3,remain4,remain5;

// wire [9:0] kwvd0,kwvd1,kwvd2,kwvd3,kwvd4,kwvd5;
// wire [9:0] kwvg0,kwvg1,kwvg2,kwvg3,kwvg4,kwvg5;

//====================================判斷為 triode or saturation ====================================================

assign tri_or_sat0 = (V_GS_0 - Vth) > V_DS_0;
assign tri_or_sat1 = (V_GS_1 - Vth) > V_DS_1;
assign tri_or_sat2 = (V_GS_2 - Vth) > V_DS_2;
assign tri_or_sat3 = (V_GS_3 - Vth) > V_DS_3;
assign tri_or_sat4 = (V_GS_4 - Vth) > V_DS_4;
assign tri_or_sat5 = (V_GS_5 - Vth) > V_DS_5;

//=================================== 計算 id and gm =================================================================

//嘗試使用較少的乘法器
// assign kwvd0 = W_0 * V_DS_0 / Kn_inverse;
// assign kwvd1 = W_1 * V_DS_1 / Kn_inverse;
// assign kwvd2 = W_2 * V_DS_2 / Kn_inverse;
// assign kwvd3 = W_3 * V_DS_3 / Kn_inverse;
// assign kwvd4 = W_4 * V_DS_4 / Kn_inverse;
// assign kwvd5 = W_5 * V_DS_5 / Kn_inverse;
// assign kwvg0 = W_0 * (V_GS_0 - Vth) / Kn_inverse;
// assign kwvg1 = W_1 * (V_GS_1 - Vth) / Kn_inverse;
// assign kwvg2 = W_2 * (V_GS_2 - Vth) / Kn_inverse;
// assign kwvg3 = W_3 * (V_GS_3 - Vth) / Kn_inverse;
// assign kwvg4 = W_4 * (V_GS_4 - Vth) / Kn_inverse;
// assign kwvg5 = W_5 * (V_GS_5 - Vth) / Kn_inverse;

// assign id0 = tri_or_sat0 ? kwvd0 * (((V_GS_0 - Vth) << 1) - V_GS_0) : (kwvg0 * (V_GS_0 - Vth));
// assign id1 = tri_or_sat1 ? kwvd1 * (((V_GS_1 - Vth) << 1) - V_GS_1) : (kwvg1 * (V_GS_0 - Vth));
// assign id2 = tri_or_sat2 ? kwvd2 * (((V_GS_2 - Vth) << 1) - V_GS_2) : (kwvg2 * (V_GS_0 - Vth));
// assign id3 = tri_or_sat3 ? kwvd3 * (((V_GS_3 - Vth) << 1) - V_GS_3) : (kwvg3 * (V_GS_0 - Vth));
// assign id4 = tri_or_sat4 ? kwvd4 * (((V_GS_4 - Vth) << 1) - V_GS_4) : (kwvg4 * (V_GS_0 - Vth));
// assign id5 = tri_or_sat5 ? kwvd5 * (((V_GS_5 - Vth) << 1) - V_GS_5) : (kwvg5 * (V_GS_0 - Vth));

// assign gm0 = tri_or_sat0 ? (kwvd0 << 1) : (kwvg0 << 1);
// assign gm1 = tri_or_sat1 ? (kwvd1 << 1) : (kwvg1 << 1);
// assign gm2 = tri_or_sat2 ? (kwvd2 << 1) : (kwvg2 << 1);
// assign gm3 = tri_or_sat3 ? (kwvd3 << 1) : (kwvg3 << 1);
// assign gm4 = tri_or_sat4 ? (kwvd4 << 1) : (kwvg4 << 1);
// assign gm5 = tri_or_sat5 ? (kwvd5 << 1) : (kwvg5 << 1);

assign id0 = tri_or_sat0 ? W_0 * ((((V_GS_0 - Vth) * V_DS_0) << 1) - V_DS_0 * V_DS_0) / Kn_inverse : W_0 * (V_GS_0 - Vth) * (V_GS_0 - Vth) / Kn_inverse;
assign id1 = tri_or_sat1 ? W_1 * ((((V_GS_1 - Vth) * V_DS_1) << 1) - V_DS_1 * V_DS_1) / Kn_inverse : W_1 * (V_GS_1 - Vth) * (V_GS_1 - Vth) / Kn_inverse;
assign id2 = tri_or_sat2 ? W_2 * ((((V_GS_2 - Vth) * V_DS_2) << 1) - V_DS_2 * V_DS_2) / Kn_inverse : W_2 * (V_GS_2 - Vth) * (V_GS_2 - Vth) / Kn_inverse;
assign id3 = tri_or_sat3 ? W_3 * ((((V_GS_3 - Vth) * V_DS_3) << 1) - V_DS_3 * V_DS_3) / Kn_inverse : W_3 * (V_GS_3 - Vth) * (V_GS_3 - Vth) / Kn_inverse;
assign id4 = tri_or_sat4 ? W_4 * ((((V_GS_4 - Vth) * V_DS_4) << 1) - V_DS_4 * V_DS_4) / Kn_inverse : W_4 * (V_GS_4 - Vth) * (V_GS_4 - Vth) / Kn_inverse;
assign id5 = tri_or_sat5 ? W_5 * ((((V_GS_5 - Vth) * V_DS_5) << 1) - V_DS_5 * V_DS_5) / Kn_inverse : W_5 * (V_GS_5 - Vth) * (V_GS_5 - Vth) / Kn_inverse;

assign gm0 = tri_or_sat0 ? (((W_0 * V_DS_0) << 1) / Kn_inverse) : ((W_0 * (V_GS_0 - Vth) << 1) / Kn_inverse);
assign gm1 = tri_or_sat1 ? (((W_1 * V_DS_1) << 1) / Kn_inverse) : ((W_1 * (V_GS_1 - Vth) << 1) / Kn_inverse);
assign gm2 = tri_or_sat2 ? (((W_2 * V_DS_2) << 1) / Kn_inverse) : ((W_2 * (V_GS_2 - Vth) << 1) / Kn_inverse);
assign gm3 = tri_or_sat3 ? (((W_3 * V_DS_3) << 1) / Kn_inverse) : ((W_3 * (V_GS_3 - Vth) << 1) / Kn_inverse);
assign gm4 = tri_or_sat4 ? (((W_4 * V_DS_4) << 1) / Kn_inverse) : ((W_4 * (V_GS_4 - Vth) << 1) / Kn_inverse);
assign gm5 = tri_or_sat5 ? (((W_5 * V_DS_5) << 1) / Kn_inverse) : ((W_5 * (V_GS_5 - Vth) << 1) / Kn_inverse);

//================================== 依照大小排序 =====================================================================

assign n0 = mode[0] ? id0 : gm0;
assign n1 = mode[0] ? id1 : gm1;
assign n2 = mode[0] ? id2 : gm2;
assign n3 = mode[0] ? id3 : gm3;
assign n4 = mode[0] ? id4 : gm4;
assign n5 = mode[0] ? id5 : gm5;

assign bigcompare0 = (n1 > n0) ? n1 : n0;
assign bigcompare1 = (n3 > n2) ? n3 : n2;
assign bigcompare2 = (n5 > n4) ? n5 : n4;
assign smallcompare0 = (n1 > n0) ? n0 : n1;
assign smallcompare1 = (n3 > n2) ? n2 : n3;
assign smallcompare2 = (n5 > n4) ? n4 : n5;

assign bigcompare3 = (remain1 > remain0) ? remain1 : remain0;
assign bigcompare4 = (remain3 > remain2) ? remain3 : remain2;
assign smallcompare3 = (remain1 > remain0) ? remain0 : remain1;
assign smallcompare4 = (remain3 > remain2) ? remain2 : remain3;

always@(*) begin
    if (bigcompare0 >= bigcompare1 & bigcompare0 >= bigcompare2) begin
        sort0 = bigcompare0;
        remain0 = bigcompare1;
        remain1 = bigcompare2;
    end
    else if (bigcompare1 > bigcompare0 & bigcompare1 >= bigcompare2) begin
        sort0 = bigcompare1;
        remain0 = bigcompare0;
        remain1 = bigcompare2;
    end
    else begin
        sort0 = bigcompare2;
        remain0 =  bigcompare0;
        remain1 = bigcompare1;
    end
end

always@(*) begin
    if (smallcompare1 > smallcompare0 & smallcompare2 > smallcompare0 ) begin
        sort5 = smallcompare0;
        remain2 = smallcompare1;
        remain3 = smallcompare2;
    end
    else if (smallcompare0 >= smallcompare1 & smallcompare2 > smallcompare1) begin
        sort5 = smallcompare1;
        remain2 = smallcompare0;
        remain3 = smallcompare2;
    end
    else begin
        sort5 = smallcompare2;
        remain2 = smallcompare0;
        remain3 = smallcompare1;
    end
end

always@(*) begin
    if (bigcompare3 >= bigcompare4) begin
        sort1 = bigcompare3;
        remain4 = bigcompare4;
    end
    else begin
        sort1 = bigcompare4;
        remain4 = bigcompare3;
    end
end

always@(*) begin
    if (smallcompare4 > smallcompare3) begin
        remain5 = smallcompare4;
        sort4 = smallcompare3;
    end
    else begin
        remain5 = smallcompare3;
        sort4 = smallcompare4;
    end
end

always@(*) begin
    if (remain4 > remain5) begin
        sort2 = remain4;
        sort3 = remain5;
    end
    else begin
        sort2 = remain5;
        sort3 = remain4;
    end
end

//========================== Calculate & Output ===========================

always@(*)begin
    case (mode)
        2'd0: out_n = sort3 + sort4 + sort5;
        2'd1: out_n = (3 * sort3) + (sort4 << 2) + (5 * sort5);
        2'd2: out_n = sort0 + sort1 + sort2;
        2'd3: out_n = (3 * sort0) + (sort1 << 2) + (5 * sort2);
    endcase
end

endmodule
