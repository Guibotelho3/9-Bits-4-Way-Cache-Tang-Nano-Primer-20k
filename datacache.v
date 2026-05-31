(* syn_keep = "true" *)
module datacache( clk, line, blk, din, wr, dout );
parameter blockBits = 3;
parameter cacheLineBits = 3;
parameter cacheSize = 256;
parameter cacheData = "cache.txt";
input clk;
input [cacheLineBits-1:0] line;
input [blockBits-1:0] blk;
input [7:0] din;
input wr;
output [7:0] dout;

reg [7:0] memory[0:cacheSize-1];
reg [7:0] dout;

always @(posedge clk )
  begin
    if (wr)
      memory[{line,blk}] <= din;
  end

always @ (*)
  begin
  dout <= memory[{line,blk}];
  end

endmodule
