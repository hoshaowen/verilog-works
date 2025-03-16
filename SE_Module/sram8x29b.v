module sram8x29b #(     //for activation
parameter DATA_WIDTH = 29,
parameter ADDRESS_WIDTH = 3
)
(
input clk,
input crd,  //chip enable
input cwr,  //write enable
input [DATA_WIDTH-1:0] wdata, //write data 
input [ADDRESS_WIDTH-1:0] waddr, //write address
input [ADDRESS_WIDTH-1:0] raddr, //read address

output reg [DATA_WIDTH-1:0] rdata //read data 
);

reg [DATA_WIDTH-1:0] _rdata;
reg [DATA_WIDTH-1:0] mem [0:4095];

always @(posedge clk) begin
    if(cwr) begin
        mem[waddr] <= wdata;
    end
end

always @(posedge clk) begin
    if(crd) begin
        _rdata <= mem[raddr];
    end
end

always @* begin
    rdata = #(1) _rdata;
end

endmodule