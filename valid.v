module valid( clk, line, data, wr, dout );
parameter cacheLineBits = 3;
parameter cacheLines    = 8;
parameter vData         = "vData.txt";

input clk;
input [cacheLineBits-1:0] line;
input data;
input wr;
output dout;

reg [cacheLines-1:0] memory;
reg dout;

integer i;

always @(posedge clk) begin
    if (wr)
        memory[line] <= data;
end

always @(*) begin
    dout = memory[line];
end

endmodule
