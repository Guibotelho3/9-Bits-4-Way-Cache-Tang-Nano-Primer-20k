cd C:\Users\Guilherme\Desktop\Cache\4way(colab_5bits) testes

C:\iverilog\bin\iverilog.exe -o sim.out tb2way.v main2way.v newFsm.v mux.v ram.v valid.v comparator.v counter.v Mtag.v datacache.v lCache.v encoder.v lru.v

C:\iverilog\bin\vvp.exe sim.out
