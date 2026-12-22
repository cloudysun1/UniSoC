ROOT := $(abspath ../..)
RAM := $(ROOT)/third_party/vortex/third_party/ramulator
SRC := $(ROOT)/rtl/memory
D ?= $(SRC)
OBJ ?= $(ROOT)/out/memory/base
API := $(ROOT)/cmodel/gem5_ext/soc_noc
FLAGS := -O3 -fPIC -I$(D) -I$(API)
.PHONY: all reference fast
all: reference fast
reference: $(OBJ)/libddr_rtl.so
fast: $(OBJ)/libddr_fast.so
$(OBJ)/libddr_rtl.so: $(D)/LiteDDR4.v $(D)/ddr_params.svh $(D)/controller.hh $(SRC)/ddr4_sim.sv $(API)/ddr_api.hh rtl.cc Makefile
	mkdir -p $(OBJ)
	verilator --cc --exe --build -j 5 --assert -Wno-WIDTH -Wno-COMBDLY -Wno-CASEINCOMPLETE -I$(D) --top-module ddr4_sim --Mdir $(OBJ)/obj -CFLAGS "$(FLAGS)" -LDFLAGS "-shared -Wl,-Bsymbolic" -o $@ $(D)/LiteDDR4.v $(SRC)/ddr4_sim.sv $(CURDIR)/rtl.cc
$(OBJ)/libddr_fast.so: fast.cc $(D)/controller.hh $(API)/ddr_api.hh $(RAM)/libramulator.so Makefile
	mkdir -p $(OBJ)
	$(CXX) -std=c++20 $(FLAGS) -I$(RAM)/src -I$(RAM)/ext/yaml-cpp/include -I$(RAM)/ext/spdlog/include -shared -o $@ $< -L$(RAM) -Wl,-rpath,$(RAM) -lramulator -Wl,-z,defs
