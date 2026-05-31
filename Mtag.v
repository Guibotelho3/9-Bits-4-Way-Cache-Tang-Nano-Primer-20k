module Mtag ( clk, line, din, wr, dout, reset );
parameter cacheLineBits = 3;
parameter tagBits       = 3;
parameter cacheLines    = 8;
parameter MTagData      = "mtagData.txt";

input clk;
input [cacheLineBits-1:0] line;
input [tagBits-1:0] din;
input wr;
output [tagBits-1:0] dout;
input reset;

reg [tagBits-1:0] memory [0:cacheLines-1];
reg [tagBits-1:0] dout;

integer i;

// Reset síncrono parametrizado + escrita no mesmo always
always @(posedge clk) begin
    if (reset) begin
        for (i = 0; i < cacheLines; i = i + 1)
            memory[i] <= {tagBits{1'b0}};
    end else if (wr) begin
        memory[line] <= din;
    end
end

always @(*) begin
    dout <= memory[line];
end

endmodule
