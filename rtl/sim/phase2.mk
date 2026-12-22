include Vsoc_top.mk
PHASE2 := $(abspath ../../../out/phase2)
$(PHASE2)/sim_trace.o: $(PHASE2)/sim_trace.cpp ../phase2_trace.hh Vsoc_top___024root.h
	$(OBJCACHE) $(CXX) $(CXXFLAGS) $(CPPFLAGS) -I.. -c -o $@ $<
$(PHASE2)/trace_soc: $(PHASE2)/sim_trace.o $(filter-out sim_main.o,$(VK_USER_OBJS)) $(VK_GLOBAL_OBJS) $(VM_PREFIX)__ALL.a $(VM_USER_LDLIBS_FILES)
	$(LINK) $(LDFLAGS) $(filter-out $(VM_USER_LDLIBS_FILES),$^) $(LOADLIBES) $(LDLIBS) $(LIBS) $(SC_LIBS) -o $@
