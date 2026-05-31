(* syn_keep = "true" *)
module ram ( clk, addr, din, wr, dout, reset );
parameter bitsRam = 9;
parameter ramSize = 512;
input clk;
input [bitsRam-1:0] addr;
input [7:0] din;
input wr;
output [7:0] dout;
input reset;

reg [7:0] memory[0:ramSize-1];
reg [7:0] dout;

always @(posedge clk)
  begin
    if (wr)
      memory[addr] <= din;
    dout <= memory[addr];
  end

integer i;
always @(posedge clk)
  if (reset)
    for (i = 0; i < ramSize; i = i+1)
      memory[i] <= i[7:0];

endmodule
