# 008_AXI2TLUL_Bridge - RTL lint, rule check and regression.
# Run with GNU make (MSYS2/Git Bash on Windows). OSS CAD Suite is used for Verilator/slang/iverilog.
PY       ?= C:/Users/PC/AppData/Local/Programs/Python/Python312/python.exe
SKILL    ?= C:/Users/PC/.dsh/skills/vlsit-rtl-generator/scripts
OSSCAD   ?= C:/Tools/oss-cad-suite

# Put OSS CAD Suite bin/ and lib/ on PATH so iverilog/vvp find their DLLs.
ifneq ($(strip $(OSSCAD)),)
  ifneq ($(wildcard $(OSSCAD)/bin),)
    OSSCAD_P := $(or $(shell cygpath -u "$(OSSCAD)" 2>/dev/null),$(OSSCAD))
    PATHSEP  := $(if $(findstring ;,$(PATH)),;,:)
    export PATH := $(OSSCAD_P)/bin$(PATHSEP)$(OSSCAD_P)/lib$(PATHSEP)$(PATH)
  endif
endif

IVERILOG ?= iverilog
VVP      ?= vvp

FLIST    := rtl/filelist.f
TOP      := m_vlsit_axi2tlul_top
TB_TOP   := tb_axi2tlul
TB_SRCS  := ../verification/env/tb_axi2tlul.sv ../verification/tests/axi2tlul_checks.sv
RUN_DIR  := verification/sim/make_verify
RUNNER   := verification/tests/vlsit_run_sim.py

.PHONY: help lint rule verify regress

help:
	@echo "make lint    - Verilator lint of $(FLIST)"
	@echo "make rule    - VLSIT RTL rule check (v2)"
	@echo "make verify  - compile + run the testbench, base configuration (iverilog)"
	@echo "make regress - regression of 8 configurations x 3 seeds (runner)"

lint:
	$(PY) $(SKILL)/vlsit_lint_rtl.py lint $(FLIST) --top $(TOP) --tool verilator

rule:
	$(PY) $(SKILL)/vlsit_rtl_check.py check rtl

verify:
	@mkdir -p $(RUN_DIR)
	cd rtl && $(IVERILOG) -g2012 -DVLSIT_SYNTHESIS -s $(TB_TOP) -o ../$(RUN_DIR)/sim.vvp -f filelist.f $(TB_SRCS)
	$(VVP) $(RUN_DIR)/sim.vvp | tee $(RUN_DIR)/verify.log | tail -5

regress:
	$(PY) $(RUNNER) regress --seeds 1,2,3
