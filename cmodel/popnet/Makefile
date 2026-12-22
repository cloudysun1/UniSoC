ROOT := $(abspath ../..)
UP := $(ROOT)/third_party/popnet_chiplet
OBJ := $(ROOT)/out/popnet
ORION := $(UP)/orion_power_beta_mar2003
CXXFLAGS := -std=c++17 -O3 -fPIC -ffunction-sections -fdata-sections -fvisibility=hidden -Wno-deprecated -I$(UP) -I$(UP)/graph_lib -I$(ORION)/power -I$(ORION)/library -DPOWER_TEST -DPOPNET_EMBEDDED
OBJS := $(addprefix $(OBJ)/,SStd.o SRGen.o flit.o mess_event.o sim_router.o sim_routing.o sim_vcarb.o configuration.o adapter.o)
vpath %.cc $(UP)
LIB ?= libpopnet_soc.so
# Re-link when switching between mesh and torus in the root build.
$(LIB): $(OBJS) $(ARCH_STAMP)
	mkdir -p $(@D)
	$(CXX) -shared -Wl,--gc-sections,-z,defs -o $@ $(OBJS)
$(OBJ)/%.o: %.cc
	mkdir -p $(OBJ)
	$(CXX) $(CXXFLAGS) $(FABRIC_FLAGS) -MMD -MP -c $< -o $@
-include $(OBJS:.o=.d)
