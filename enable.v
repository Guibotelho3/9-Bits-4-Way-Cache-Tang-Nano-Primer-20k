module enable( input clk, input FSMrst, input [1:0] FSMaction, input [1:0] L, output reg [1:0] en);

parameter Nada      = 2'b00;
parameter ActionV0  = 2'b01;
parameter ActionV1  = 2'b10;
parameter ActionLRU = 2'b11;

wire [2:0] x;
assign x = {FSMrst,FSMaction};
always @(posedge clk)
begin
 if(FSMrst==1'b1)
  en <= 2'b00;
 else if (FSMaction == ActionV0 )
  en <= 2'b01;
 else if (FSMaction == ActionV1 )
  en <= 2'b10;
else if (FSMaction == ActionLRU )
  en <= L;
end
endmodule
