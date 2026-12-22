
.SUFFIXES:
MAKEFLAGS += -r								#prevents cc from running on our .s file
MAKEFILE := $(lastword $(MAKEFILE_LIST))	#keeps track of mf edit, rebuild if so
.DEFAULT_GOAL := all

#use bash, not sh, pipefail stops tee from giving success error codes
SHELL		:= /bin/bash
.SHELLFLAGS	:= -o pipefail -c

VERILATOR	:= verilator
UVM_HOME	?= $(HOME)/src/uvm
SV_DIR		?= ./1_Introduction
SEED		?= 1
TRACE		?= 1
COVERAGE	?= 0

LOG_DIR			:= ./logs

TOP ?= tb_top
BUILD_DIR := ./build
TB_FILES := $(UVM_HOME)/src/uvm_pkg.sv \
			./uvm_tb/uvm_tb_pkg.sv \
			./uvm_tb/uvm_tb.sv

SRC_FILES	:= $(UVM_HOME)/src/uvm_pkg.sv $(SV_DIR)/reg_if.sv $(SV_DIR)/reg_block.sv $(SV_DIR)/reg_pkg.sv $(SV_DIR)/tb_top.sv

SIM_EXE		:= $(BUILD_DIR)/sim

#both lint and build
COMMON_FLAGS := -I$(UVM_HOME)/src --timing --assert -sv --top-module $(TOP) \
                '+define+GOLD_FILE="$(GOLD_FILE)"' -Wno-fatal \
				+incdir+$(UVM_HOME)/src -Wno-WIDTHEXPAND 

UVM_DPI_FLAGS := $(UVM_HOME)/src/dpi/uvm_dpi.cc -CFLAGS -DUVM_DPI_NO_PLI

VFLAGS := $(COMMON_FLAGS) $(UVM_DPI_FLAGS) --vpi --binary -j 0 -Mdir $(BUILD_DIR) -o sim

ifeq ($(TRACE),1)
  VFLAGS += --trace-vcd
endif

ifeq ($(COVERAGE),1)
  VFLAGS += --coverage
endif

#used to find out if we need to rebuild with new gold.vh
FLAGS_FILE := $(BUILD_DIR)/.flags
export STAMP_TEXT := $(VFLAGS) $(SRC_FILES)

.PHONY: all run lint clean FORCE
FORCE:

all: run

#ensures that we rebuild if the ASM= changes (or any flags) from one run to another
$(FLAGS_FILE): FORCE | $(BUILD_DIR)
	@printf '%s\n' "$$STAMP_TEXT" | cmp -s - $@ || printf '%s\n' "$$STAMP_TEXT" > $@

$(LOG_DIR) $(BUILD_DIR):
	mkdir -p $@

#log and build dir just need to be there, date modified not checked
$(SIM_EXE): $(SRC_FILES) $(GOLD_FILE) $(MAKEFILE) $(FLAGS_FILE) | $(LOG_DIR) $(BUILD_DIR)
	$(VERILATOR) $(VFLAGS) $(SRC_FILES) 2>&1 | tee $(LOG_DIR)/build.log

#check sim.exe rule, and mem init rules, if out of date rerun sim.exe
run: $(SIM_EXE) | $(LOG_DIR)
	./$(SIM_EXE) +verilator+seed+$(SEED) 2>&1 | tee $(LOG_DIR)/sim.log

#only runs when called explicitly, runs lint
lint: | $(LOG_DIR)
	$(VERILATOR) --lint-only $(COMMON_FLAGS) $(SRC_FILES) 2>&1 | tee $(LOG_DIR)/lint.log

#only runs when called explicitly, cleans files including work folder
clean:
	rm -rf $(BUILD_DIR) $(ASM_OUT) *.fst *.vcd coverage.dat

