module comparator(out, tag, tag_in);
parameter bitsTag = 3;
  output  out;
  input   [bitsTag-1:0] tag;
  input   [bitsTag-1:0] tag_in;

// Usa pelo menos 2 bits para evitar que o sintetizador
// inline o módulo quando bitsTag=1
wire [1:0] tag_ext    = {1'b0, tag[0]};
wire [1:0] tag_in_ext = {1'b0, tag_in[0]};

generate
  if (bitsTag > 1)
    assign out = (tag == tag_in) ? 1 : 0;
  else
    assign out = (tag_ext == tag_in_ext) ? 1 : 0;
endgenerate

endmodule
