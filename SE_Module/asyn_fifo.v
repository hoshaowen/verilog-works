module asyn_fifo (
    input rclk,wclk,reset,
    input [28:0] wdata,
    input wen,ren,
    output full,empty,
    output reg [28:0] rdata);

wire [3:0] rctrl_out,wctrl_out;
wire [3:0] rptr,wptr;
wire [3:0] rptr_syn,wptr_syn;
wire [3:0] raddr_syn,waddr_syn;
wire wen_to_ram,ren_to_ram;

assign wen_to_ram = wen & (!full);
assign ren_to_ram = ren & (!empty);

dual_ram ram(.rclk(rclk), .wclk(wclk), .wdata(wdata), .raddr(rctrl_out[2:0]), .waddr(wctrl_out[2:0]), .wen(wen_to_ram), .ren(ren_to_ram), .rdata(rdata));
raddr_ctrl rctrl(.clk(rclk), .reset(reset), .ren(ren), .empty(empty), .raddr(rctrl_out));
waddr_ctrl wctrl(.clk(wclk), .reset(reset), .wen(wen), .full(full), .waddr(wctrl_out));
addr_to_ptr raddr_to_rptr(.addr(rctrl_out), .ptr(rptr));
addr_to_ptr waddr_to_wptr(.addr(wctrl_out), .ptr(wptr));
ptr_to_addr wptr_to_waddr(.ptr(wptr_syn), .addr(waddr_syn));
ptr_to_addr rptr_to_raddr(.ptr(rptr_syn), .addr(raddr_syn));

synchronizer rptr_to_wctrl1(.D(rptr[0]), .Q(rptr_syn[0]), .clk(wclk), .reset(reset));
synchronizer rptr_to_wctrl2(.D(rptr[1]), .Q(rptr_syn[1]), .clk(wclk), .reset(reset));
synchronizer rptr_to_wctrl3(.D(rptr[2]), .Q(rptr_syn[2]), .clk(wclk), .reset(reset));
synchronizer rptr_to_wctrl4(.D(rptr[3]), .Q(rptr_syn[3]), .clk(wclk), .reset(reset));
synchronizer wptr_to_rctrl1(.D(wptr[0]), .Q(wptr_syn[0]), .clk(rclk), .reset(reset));
synchronizer wptr_to_rctrl2(.D(wptr[1]), .Q(wptr_syn[1]), .clk(rclk), .reset(reset));
synchronizer wptr_to_rctrl3(.D(wptr[2]), .Q(wptr_syn[2]), .clk(rclk), .reset(reset));
synchronizer wptr_to_rctrl4(.D(wptr[3]), .Q(wptr_syn[3]), .clk(rclk), .reset(reset));

FULL Full(.waddr(wctrl_out), .raddr(raddr_syn), .full(full));
EMPTY Empty(.waddr(waddr_syn), .raddr(rctrl_out), .empty(empty));

endmodule

module dual_ram (

input rclk,wclk,
input [28:0] wdata,
input [2:0] raddr,waddr,
input wen,ren,
output reg [28:0] rdata);

reg [28:0] ram [7:0];

always@(posedge wclk)begin
    if(wen)
        ram[waddr] <= wdata;
end

always@(posedge rclk) begin
    if(ren)
        rdata <= ram[raddr];
end

endmodule

module raddr_ctrl(
    input clk,reset,
    input ren,empty,
    output reg [3:0] raddr);

always@(posedge clk or posedge reset)begin
    if(reset)
        raddr <= 4'd0;
    else if (ren && !empty)
        raddr <= raddr + 4'd1;
end

endmodule

module waddr_ctrl(
    input clk,reset,
    input wen,full,
    output reg [3:0] waddr);

always @(posedge clk or posedge reset) begin
    if (reset)
        waddr <= 4'd0;
    else if (wen && !full)
        waddr <= waddr + 4'd1;
end

endmodule

module addr_to_ptr (
    input [3:0] addr,
    output [3:0] ptr);

assign ptr[0] = addr[0]^addr[1];
assign ptr[1] = addr[1]^addr[2];
assign ptr[2] = addr[2]^addr[3];
assign ptr[3] = addr[3];

endmodule

module ptr_to_addr (
    input [3:0] ptr,
    output [3:0] addr);

assign addr[3] = ptr[3];
assign addr[2] = addr[3]^ptr[2];
assign addr[1] = addr[2]^ptr[1];
assign addr[0] = addr[1]^ptr[0];

endmodule

module FULL (
    input [3:0] waddr,raddr,
    output reg full);

always@(*)begin
    if(waddr[2:0] == raddr[2:0] && (waddr[3]^raddr[3]))
        full = 1'b1;
    else
        full = 1'b0;
end
endmodule

module EMPTY (
    input [3:0] waddr,raddr,
    output reg empty);

always@(*)begin
    if(waddr == raddr)
        empty = 1'b1;
    else
        empty = 1'b0;
end
endmodule

module synchronizer(D, Q, clk, reset);
  input D;
  input clk;
  input reset;  
  
  output Q;
   
  reg A1,A2;
  
  assign Q = A2;
  
  always@(posedge clk or posedge reset)
  begin
    if(reset)
	  A1 <= 0;
	else
	  A1 <= D;  
  end
  
  always@(posedge clk or posedge reset)
  begin
    if(reset)
	  A2 <= 0;
	else
	  A2 <= A1;  
  end

endmodule