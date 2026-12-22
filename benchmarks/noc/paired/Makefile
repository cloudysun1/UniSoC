ROOT := $(abspath ../../..)
OBJ := $(ROOT)/out/noc/paired
LIB := $(ROOT)/cmodel/popnet
TOP := $(ROOT)/rtl/constellation/Constellation.sv
$(OBJ)/check: check.cpp $(TOP) $(LIB)/libpopnet_soc.so $(ROOT)/cmodel/gem5_ext/soc_noc/popnet_api.hh
	mkdir -p $(OBJ)
	verilator --cc --exe --build -j 12 -Wno-WIDTH --assert --top-module Constellation_NoC \
	  --Mdir $(OBJ) -CFLAGS "-std=c++17 -I$(ROOT)/cmodel/gem5_ext/soc_noc" \
	  -LDFLAGS "-L$(LIB) -Wl,-rpath,$(LIB) -lpopnet_soc" -o check $(TOP) $(CURDIR)/check.cpp
