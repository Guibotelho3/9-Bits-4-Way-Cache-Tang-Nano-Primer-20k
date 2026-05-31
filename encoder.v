module encoder( input [3:0] cv, output [1:0] outmux, output hit);
assign hit = cv[0]|cv[1]|cv[2]|cv[3];
// AQUI TEM DON'T CARE
assign outmux[1] = cv[3] | cv[2]; //cv[0] tem c[1]&v[1], ou and1 igual esta na main
assign outmux[0] = cv[3] | cv[1]; //cv[0] tem c[1]&v[1], ou and1 igual esta na main
endmodule
