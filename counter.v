module counter(out, clk, reset, End);
  parameter bitsBlock = 3;
  parameter blockSize = 8;
  output [bitsBlock-1:0] out;
  input clk, reset;
  output End;

  reg [bitsBlock-1:0] out;
  reg End;

  wire [bitsBlock-1:0] limitCounter = blockSize - 1;

  always @(posedge clk or posedge reset)
    begin
      if (reset)
        begin
          out <= {bitsBlock{1'b0}};
          End <= 1'b0;
        end
      else
        begin
          out <= out + {{(bitsBlock-1){1'b0}}, 1'b1};
          End <= (out == limitCounter);
        end
    end

endmodule
