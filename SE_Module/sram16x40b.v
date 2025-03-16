module sram16x40b #(     //for activation
parameter DATA_WIDTH = 40,
parameter ADDRESS_WIDTH = 4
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
reg [DATA_WIDTH-1:0] mem [0:15];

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

task load_param(
    input integer index,
    input [DATA_WIDTH-1:0] param_input
);
    mem[index] = param_input;
endtask

endmodule