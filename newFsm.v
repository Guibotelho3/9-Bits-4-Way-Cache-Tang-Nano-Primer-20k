module newFsm(
  input wire clk, reset, END, hit,
  input [1:0] l0, l1, l2, l3,
  input [3:0] v,c,
  output reg Twr0, Dwr0, Twr1, Dwr1, Twr2, Dwr2, Twr3, Dwr3, Rwr, Cnt, Mux, Done, Fsm0, Fsm1, Fsm2, Fsm3, lruSel,
  output reg [1:0] Chosen);

reg [3:0] state;

parameter
    ReadTag    = 4'b0000,
    ReadData   = 4'b0001,
    OutOfCache = 4'b0010,
    Miss       = 4'b0011,

    ReadBlk0   = 4'b0100,
    ReadBlk1   = 4'b0101,
    ReadBlk2   = 4'b0110,
    ReadBlk3   = 4'b0111,

    UpdateTag0 = 4'b1000,
    UpdateTag1 = 4'b1001,
    UpdateTag2 = 4'b1010,
    UpdateTag3 = 4'b1011,

    EmptyP0    = 4'b1100,
    EmptyP1    = 4'b1101,
    EmptyP2    = 4'b1110,
    EmptyP3    = 4'b1111;

/* State register (synchronous reset) */
always @(posedge clk or posedge reset)
begin
  if (reset)
    begin
      state <= ReadTag;
    end
  else
    case (state)
    ReadTag:
      begin
      if (hit)  state <= ReadData;
      else state <= Miss;
      end

    ReadData:
      begin
      state <= ReadTag;
      end

    Miss:
      begin
      if(~v[0]) state <= EmptyP0;
      else if(~v[1]) state <= EmptyP1;
      else if(~v[2]) state <= EmptyP2;
      else if(~v[3]) state <= EmptyP3;
      else state <= OutOfCache;
      end

    OutOfCache:
      begin
      if(l0[1] == 1 && l0[0] == 1) state <= EmptyP0;
      else if(l1[1] == 1 && l1[0] == 1) state <= EmptyP1;
      else if(l2[1] == 1 && l2[0] == 1) state <= EmptyP2;
      else state <= EmptyP3;
      end

    EmptyP0:
      begin
      state <= ReadBlk0;
      end

    EmptyP1:
      begin
      state <= ReadBlk1;
      end

    EmptyP2:
      begin
      state <= ReadBlk2;
      end

    EmptyP3:
      begin
      state <= ReadBlk3;
      end

    ReadBlk0:
      begin
      if(END) state <= UpdateTag0;
      else if(~END) state <= ReadBlk0;
      end

    ReadBlk1:
      begin
      if(END) state <= UpdateTag1;
      else if(~END) state <= ReadBlk1;
      end

    ReadBlk2:
      begin
      if(END) state <= UpdateTag2;
      else if(~END) state <= ReadBlk2;
      end

    ReadBlk3:
      begin
      if(END) state <= UpdateTag3;
      else if(~END) state <= ReadBlk3;
      end

    UpdateTag0:
      begin
      state <= ReadTag;
      end

    UpdateTag1:
      begin
      state <= ReadTag;
      end

    UpdateTag2:
      begin
      state <= ReadTag;
      end

    UpdateTag3:
      begin
      state <= ReadTag;
      end

  endcase
end

/* Output logic */
always @(*) begin
  Cnt = (state != ReadBlk0 && state != ReadBlk1 && state != ReadBlk2 && state != ReadBlk3);

  Twr0 = (state == UpdateTag0);
  Dwr0 = (state == ReadBlk0);

  Twr1 = (state == UpdateTag1);
  Dwr1 = (state == ReadBlk1);

  Twr2 = (state == UpdateTag2);
  Dwr2 = (state == ReadBlk2);

  Twr3 = (state == UpdateTag3);
  Dwr3 = (state == ReadBlk3);

  // RAM é escrita durante ReadBlk (busca de bloco da memória principal)
  // Sem isso o sintetizador prova Ram2Cache=0 e elimina datacache
  Rwr = (state == ReadBlk0 || state == ReadBlk1 || state == ReadBlk2 || state == ReadBlk3);
  //antes essa linha era so Mux = (state == ReadBlk0 || state == ReadBlk1)
  Mux = (state == ReadBlk0 || state == ReadBlk1 || state == ReadBlk2 || state == ReadBlk3);

  Done = (state == ReadData);

  lruSel = (state[3] || state == ReadData);

  Fsm0 = (state != EmptyP0);
  Fsm1 = (state != EmptyP1);
  Fsm2 = (state != EmptyP2);
  Fsm3 = (state != EmptyP3);

  Chosen = {state[1], state[0]};
end

endmodule
