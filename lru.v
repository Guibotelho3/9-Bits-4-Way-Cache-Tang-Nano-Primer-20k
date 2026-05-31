module lru( input sel, input [1:0] L, input [1:0] updated, output reg [1:0] Lnew);
wire [3:0] x;
assign x = {L,updated};
always @ (*)
  if (sel) begin
    case (x)
      4'b0000: Lnew = 0;
      4'b0001: Lnew = 1;
      4'b0010: Lnew = 1;
      4'b0011: Lnew = 1;
      4'b0100: Lnew = 1;
      4'b0101: Lnew = 0;
      4'b0110: Lnew = 2;
      4'b0111: Lnew = 2;
      4'b1000: Lnew = 2;
      4'b1001: Lnew = 2;
      4'b1010: Lnew = 0;
      4'b1011: Lnew = 3;
      4'b1100: Lnew = 3;
      4'b1101: Lnew = 3;
      4'b1110: Lnew = 3;
      4'b1111: Lnew = 0;
    endcase

  end
  else Lnew = L;
endmodule
