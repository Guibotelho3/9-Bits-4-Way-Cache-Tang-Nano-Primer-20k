(* syn_keep = "true" *)
module  mux(
din_0      , // Mux first input
din_1      , // Mux Second input
sel        , // Select input
mux_out      // Mux output
);
parameter bitsBlock = 3;
//-----------Input Ports---------------
input [bitsBlock-1:0] din_0;
input [bitsBlock-1:0] din_1;
input sel ;
//-----------Output Ports---------------
output [bitsBlock-1:0] mux_out;
//-------------Code Start-----------------
assign mux_out = (sel) ? din_1 : din_0;

endmodule //End Of Module mux
