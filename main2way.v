
// Os módulos abaixo são compilados automaticamente pelo Gowin a partir dos arquivos .v do projeto.
// Não usar `include para evitar definições duplicadas de módulos.

module cache_4way_read_only(
clk, reset, address, dout_dbg, done_dbg, hit_dbg, lru_dbg
);
parameter cacheSize     = 256;
parameter ramSize       = 512;
parameter blockSize     = 8;
parameter cacheLines    = 8;
parameter cacheLineBits = 3;
parameter ramBits       = 9;
parameter blockBits     = 3;
parameter tagBits       = 3;

input clk;
input reset;
input [ramBits-1:0] address;
wire [7:0] din;
assign din = 8'hAA; // dado fixo para preenchimento da RAM durante MISS

output [7:0] dout_dbg;
output       done_dbg;
output       hit_dbg;
output [7:0] lru_dbg;  // ancora LRU1/2/3 e mux0/1/2 diretamente

reg [7:0] dout;

wire Done;
wire hit;
// Debug com LEDs — visível ao olho humano
// Divisor de clock: 27MHz → ~1.5Hz (muda a cada ~0.3s)
// dout_dbg[4:0] = endereço atual sendo processado
// dout_dbg[5]   = HIT do acesso atual (aceso = HIT)
// dout_dbg[6]   = MISS do acesso atual (aceso = MISS)
// dout_dbg[7]   = Done (operação concluída)
// done_dbg      = pisca a cada operação Done
// hit_dbg       = aceso quando hit=1 no momento do Done
// ---------------------------------------------------------------

// Divisor de clock: 27_000_000 / 2^24 ≈ 1.6Hz — visível ao olho
reg [23:0] clk_div;
wire       clk_slow = clk_div[23];
always @(posedge clk) begin
    if (reset) clk_div <= 24'd0;
    else       clk_div <= clk_div + 24'd1;
end

// Registra hit/miss no momento do Done para exibição lenta
reg last_hit;
reg last_miss;
reg done_prev_led;
always @(posedge clk) begin
    if (reset) begin
        last_hit      <= 1'b0;
        last_miss     <= 1'b0;
        done_prev_led <= 1'b0;
    end else begin
        done_prev_led <= Done;
        if (Done && !done_prev_led) begin
            last_hit  <= hit;
            last_miss <= ~hit;
        end
    end
end

// Saídas de debug — atualizadas no clock lento para serem visíveis
reg [7:0] dout_dbg_r;
reg       done_dbg_r;
reg       hit_dbg_r;
// Atualiza sinais de debug em borda de `clk` com habilitação lenta
always @(posedge clk) begin
    if (reset) begin
        dout_dbg_r <= 8'h00;
        done_dbg_r <= 1'b0;
        hit_dbg_r  <= 1'b0;
    end else if (clk_div[23]) begin
        // [4:0] = endereço atual (LSB), [5] = HIT, [6] = MISS, [7] = Done
        dout_dbg_r <= {Done, last_miss, last_hit, address[4:0]};
        done_dbg_r <= last_hit;   // LED0: aceso = último acesso foi HIT
        hit_dbg_r  <= last_miss;  // LED1: aceso = último acesso foi MISS
    end
end

assign done_dbg = done_dbg_r;
assign hit_dbg  = hit_dbg_r;
assign dout_dbg = dout_dbg_r;

wire [cacheLineBits-1:0] line;

wire [blockBits-1:0] blk;

wire [tagBits-1:0] tag;

// Usa assign com part-select fixo via parameter — Gowin aceita parameters em índices
assign tag  = address[ramBits-1 : blockBits+cacheLineBits];
assign line = address[blockBits+cacheLineBits-1 : blockBits];
assign blk  = address[blockBits-1 : 0];

wire Twr0,Dwr0,Twr1,Dwr1,Twr2,Dwr2,Twr3,Dwr3,Rwr,LruSel;
wire END, Cnt, Dmux;
// hit e Done já declarados acima
wire fsm0,fsm1,fsm2,fsm3;
wire [3:0] c,v;
wire [1:0] Lnew0, Lnew1, Lnew2, Lnew3;
wire [7:0] Ram2Cache;
wire [blockBits-1:0] Mux1;
wire [blockBits-1:0] Muxout;
wire MuxSel;
wire [tagBits-1:0] Tout0;
wire [tagBits-1:0] Tout1;
wire [tagBits-1:0] Tout2;
wire [tagBits-1:0] Tout3;
wire [1:0] Lout0,Lout1,Lout2,Lout3;
wire [7:0] Cache4out0;
wire [7:0] Cache4out1;
wire [7:0] Cache4out2;
wire [7:0] Cache4out3;
wire [1:0] Chosen;

wire [1:0] outmuxencoder;
wire [7:0] cache_selected;
assign cache_selected = outmuxencoder[1] ? (outmuxencoder[0] ? Cache4out3 : Cache4out2)
                                         : (outmuxencoder[0] ? Cache4out1 : Cache4out0);

// Registra dout apenas quando a FSM sinaliza Done (HIT confirmado)
// Isso cria dependência real FSM → registrador → saída, impedindo sweep
always @(posedge clk) begin
    if (reset)
        dout <= 8'h00;
    else if (Done)
        dout <= cache_selected;
end

newFsm  FSM(
  .clk (clk),
  .reset (reset),
  .c (c) ,
  .v (v),
  .lruSel (LruSel),
  .l0 (Lnew0),
  .l1 (Lnew1),
  .l2 (Lnew2),
  .l3 (Lnew3),
  .END (END),
  .Twr0 (Twr0),
  .Dwr0 (Dwr0),
  .Twr1 (Twr1),
  .Dwr1 (Dwr1),
  .Twr2 (Twr2),
  .Dwr2 (Dwr2),
  .Twr3 (Twr3),
  .Dwr3 (Dwr3),
  .Rwr (Rwr),
  .Cnt (Cnt),
  .hit (hit),
  .Mux (MuxSel),
  .Done(Done), .Fsm0 (fsm0), .Fsm1 (fsm1), .Fsm2 (fsm2), .Fsm3 (fsm3), .Chosen(Chosen));


// Valid inline — evita sweep quando cacheLines é pequeno
reg valid_mem0 [0:cacheLines-1];
reg valid_mem1 [0:cacheLines-1];
reg valid_mem2 [0:cacheLines-1];
reg valid_mem3 [0:cacheLines-1];

integer vi;
always @(posedge clk) begin
    if (reset) begin
        for (vi = 0; vi < cacheLines; vi = vi + 1) begin
            valid_mem0[vi] <= 1'b0;
            valid_mem1[vi] <= 1'b0;
            valid_mem2[vi] <= 1'b0;
            valid_mem3[vi] <= 1'b0;
        end
    end else begin
        if (Twr0) valid_mem0[line] <= 1'b1;
        if (Twr1) valid_mem1[line] <= 1'b1;
        if (Twr2) valid_mem2[line] <= 1'b1;
        if (Twr3) valid_mem3[line] <= 1'b1;
    end
end

assign v[0] = valid_mem0[line];
assign v[1] = valid_mem1[line];
assign v[2] = valid_mem2[line];
assign v[3] = valid_mem3[line];


// Mtag inline — evita sweep quando tagBits/cacheLines são pequenos
// Registros de tag para cada way, parametrizados
reg [tagBits-1:0] tag_mem0 [0:cacheLines-1];
reg [tagBits-1:0] tag_mem1 [0:cacheLines-1];
reg [tagBits-1:0] tag_mem2 [0:cacheLines-1];
reg [tagBits-1:0] tag_mem3 [0:cacheLines-1];

integer ti;
always @(posedge clk) begin
    if (reset) begin
        for (ti = 0; ti < cacheLines; ti = ti + 1) begin
            tag_mem0[ti] <= {tagBits{1'b0}};
            tag_mem1[ti] <= {tagBits{1'b0}};
            tag_mem2[ti] <= {tagBits{1'b0}};
            tag_mem3[ti] <= {tagBits{1'b0}};
        end
    end else begin
        if (Twr0) tag_mem0[line] <= tag;
        if (Twr1) tag_mem1[line] <= tag;
        if (Twr2) tag_mem2[line] <= tag;
        if (Twr3) tag_mem3[line] <= tag;
    end
end

assign Tout0 = tag_mem0[line];
assign Tout1 = tag_mem1[line];
assign Tout2 = tag_mem2[line];
assign Tout3 = tag_mem3[line];

// Comparadores inline — evita sweep de módulos com tagBits pequeno
// A lógica é equivalente ao módulo comparator mas não pode ser "swept"
assign c[0] = (tag == Tout0) ? 1'b1 : 1'b0;
assign c[1] = (tag == Tout1) ? 1'b1 : 1'b0;
assign c[2] = (tag == Tout2) ? 1'b1 : 1'b0;
assign c[3] = (tag == Tout3) ? 1'b1 : 1'b0;


(* syn_keep = "true" *) datacache #(blockBits,cacheLineBits,cacheSize,"cache0.txt") dcache0( .clk (clk), .line (line), .blk(Muxout),
                  .din(Ram2Cache), .wr(Dwr0), .dout(Cache4out0) );
(* syn_keep = "true" *) datacache #(blockBits,cacheLineBits,cacheSize,"cache1.txt") dcache1( .clk (clk), .line (line), .blk(Muxout),
                  .din(Ram2Cache), .wr(Dwr1), .dout(Cache4out1) );
(* syn_keep = "true" *) datacache #(blockBits,cacheLineBits,cacheSize,"cache2.txt") dcache2( .clk (clk), .line (line), .blk(Muxout),
                  .din(Ram2Cache), .wr(Dwr2), .dout(Cache4out2) );
(* syn_keep = "true" *) datacache #(blockBits,cacheLineBits,cacheSize,"cache3.txt") dcache3( .clk (clk), .line (line), .blk(Muxout),
                  .din(Ram2Cache), .wr(Dwr3), .dout(Cache4out3) );

wire [1:0] Lout_0vs1;
wire [1:0] Lout_2vs3;

wire [1:0] UpdatedLRU;

// Registrador que quebra o loop combinacional:
// UpdatedLRU → LRU → Lnew → lCache → Lout → mux → UpdatedLRU
// Sem esse reg, o sintetizador detecta loop puro e elimina LRU1/2/3 e mux0/1/2
reg [1:0] UpdatedLRU_reg;
always @(posedge clk) begin
    if (reset)
        UpdatedLRU_reg <= 2'b00;
    else
        UpdatedLRU_reg <= UpdatedLRU;
end

wire [1:0] RealChosen;

assign RealChosen = Done ? outmuxencoder : Chosen;

mux #(2) mux0( .din_0 (Lout0), .din_1(Lout1), .sel(RealChosen[0]) , .mux_out (Lout_0vs1));
mux #(2) mux1( .din_0 (Lout2), .din_1(Lout3), .sel(RealChosen[0]) , .mux_out (Lout_2vs3));

mux #(2) mux2( .din_0(Lout_0vs1), .din_1(Lout_2vs3), .sel(RealChosen[1]) , .mux_out (UpdatedLRU));

wire and0;
assign and0 = c[0] & v[0];
lru LRU0( .sel(LruSel), .L(Lout0), .updated(UpdatedLRU_reg), .Lnew(Lnew0));

wire and1;
assign and1 = c[1] & v[1];
lru LRU1( .sel(LruSel), .L(Lout1), .updated(UpdatedLRU_reg), .Lnew(Lnew1));

wire and2;
assign and2 = c[2] & v[2];
lru LRU2( .sel(LruSel), .L(Lout2), .updated(UpdatedLRU_reg), .Lnew(Lnew2));

wire and3;
assign and3 = c[3] & v[3];
lru LRU3( .sel(LruSel), .L(Lout3), .updated(UpdatedLRU_reg), .Lnew(Lnew3));


lCache #(cacheLineBits,cacheLines,"lCache0.txt", 0) L0( .clk (clk), .rst(reset), .data (Lnew0), .line(line),
       .wr(fsm0), .dout(Lout0));
lCache #(cacheLineBits,cacheLines,"lCache1.txt", 1) L1( .clk (clk), .rst(reset), .data (Lnew1), .line(line),
       .wr(fsm1), .dout(Lout1));
lCache #(cacheLineBits,cacheLines,"lCache2.txt", 2) L2( .clk (clk), .rst(reset), .data (Lnew2), .line(line),
       .wr(fsm2), .dout(Lout2));
lCache #(cacheLineBits,cacheLines,"lCache3.txt", 3) L3( .clk (clk), .rst(reset), .data (Lnew3), .line(line),
       .wr(fsm3), .dout(Lout3));

encoder enc(.cv({and3,and2,and1,and0}), .outmux(outmuxencoder), .hit(hit));

// Address is provided externally via port `address` to avoid hardcoded sequences

(* syn_keep = "true" *) ram #(ramBits,ramSize) R ( .clk(clk), .addr({tag,line,Muxout}), .din(din), .wr(Rwr), .dout(Ram2Cache), .reset(reset) );

(* syn_keep = "true" *) mux #(blockBits) DataMux( .din_0 (blk), .din_1(Mux1), .sel(MuxSel) , .mux_out (Muxout));

(* syn_keep = "true" *) counter #(blockBits,blockSize) count(.out(Mux1), .clk(clk), .reset(Cnt), .End(END));

// state_dbg_r removido — loop combinacional resolvido com UpdatedLRU_reg

// lru_dbg: ancora LRU1/2/3 e mux0/1/2 com caminho direto para saída física
// Lnew1/2 vêm de LRU1/2; Lout_0vs1 vem de mux0; Lout_2vs3 vem de mux1
// UpdatedLRU vem de mux2
reg [7:0] lru_dbg_r;
always @(posedge clk) begin
    if (reset)
        lru_dbg_r <= 8'h00;
    else
        // c[3], c[2] ancora comp3, comp2 (inline)
        // Tout0[0] ancora T0 (Mtag), Tout1[0] ancora T1
        // Tout2[0] ancora T2, Tout3[0] ancora T3
        // Lnew1[0] ancora LRU1, Lnew2[0] ancora LRU2
        // Lnew3[0] ancora LRU3, Lout_0vs1[0] ancora mux0
        // Tout0..2 ancora tag_mem0..2, Lout_2vs3[0] ancora mux1
        // Lnew1/2/3 ancora LRU1/2/3, Lout_0vs1[0] ancora mux0
        // Também ORamos bits de saída de RAM/MUX/datacache para evitar sweep
        lru_dbg_r <= {Tout0[0], Tout1[0], Tout2[0], Lout_2vs3[0], Lnew1[0], Lnew2[0], Lnew3[0],
                  Lout_0vs1[0] | Cache4out0[0] | Cache4out1[0] | Cache4out2[0] | Cache4out3[0] | Ram2Cache[0] | Muxout[0]};
end
assign lru_dbg = lru_dbg_r;


endmodule
