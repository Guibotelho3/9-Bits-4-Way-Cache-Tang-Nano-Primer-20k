module lCache ( clk, rst, line, data, wr, dout );
parameter cacheLineBits = 3;
parameter cacheLines    = 8;
parameter lData         = "lData.txt";
parameter resetLRU      = 0;

input clk;
input [cacheLineBits-1:0] line;
input [1:0] data;
input wr;
input rst;
output [1:0] dout;

reg [1:0] memory [0:cacheLines-1];
reg [1:0] dout;

integer i;

// Reset síncrono + escrita no mesmo always
always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < cacheLines; i = i + 1)
            memory[i] <= resetLRU[1:0]; // 2 LSBs do parâmetro de reset
    end else if (wr) begin
        memory[line] <= data;
    end
end

always @(*) begin
    dout = memory[line];
end

endmodule
