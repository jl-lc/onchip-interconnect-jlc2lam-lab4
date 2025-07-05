TEST ?= token_bucket
DATA_FILE ?= sporadic_delays.hex
DATA_DIR ?= data
DATA_PATH ?= $(DATA_DIR)/$(DATA_FILE)
DEFINE_X ?= 2
DEFINE_Y ?= 2
SIGMA ?= 5
RATE ?= 16
RUN_CYCLES ?= 4096

SIM_DIR = sim/
VCD ?= 0
VCD_FILE_STR ?= $(TEST).vcd
SRC =  rtl/client.sv rtl/token_bucket.sv
TOP = top

VFLAGS = -DDATA_PATH=\"../$(DATA_PATH)\" -DTRACE_FILE=\"output.hex\" -DMAX_TEST_DEPTH=4096 -DPACKET_TRACE_PATH=\"../pattern_gen/trace.hex\" -GSIGMA=$(SIGMA) -GRATE=$(RATE)

ifeq ($(VCD), 1)
VFLAGS+= --trace
_CFLAGS+= -DVCD -CFLAGS -DVCD_FILE=\\\"$(VCD_FILE_STR)\\\"
endif

compile: $(SRC) tb/test_base.cpp
	mkdir -p $(SIM_DIR)
	verilator $(VFLAGS) -sv \
		-CFLAGS $(_CFLAGS) \
		-Irtl \
		-Itb \
		--clk clk \
		--cc $(SRC) \
		tb/test_$(TEST).sv \
		--exe tb/test_base.cpp \
		-top-module top \
		--Mdir $(SIM_DIR)
	make -C $(SIM_DIR) -f V$(TOP).mk V$(TOP) 

run: compile
	echo "Verilator Running Test"
	cd $(SIM_DIR) && ./V$(TOP) $(RUN_CYCLES)

prep: 
	make clean
	make run TEST=token_bucket RUN_CYCLES=4096
	mv $(SIM_DIR)/output.hex $(DATA_DIR)/token_bucket_golden.hex
	make clean
	make run TEST=token_bucket RUN_CYCLES=4096 DATA_FILE=delay_simple.hex
	mv $(SIM_DIR)/output.hex $(DATA_DIR)/token_bucket_simple_golden.hex
	make clean
	make run TEST=client RUN_CYCLES=4096
	sort $(SIM_DIR)/output.hex > $(DATA_DIR)/client_golden.hex
	make clean
	make run TEST=client RUN_CYCLES=4096 DATA_FILE=delay_simple.hex
	sort $(SIM_DIR)/output.hex > $(DATA_DIR)/client_golden_simple.hex

grade.csv: grade.sh rtl/* tb/* data/*
	./grade.sh > grade.csv

.PHONY: clean grade.csv

clean:
	rm -rf $(SIM_DIR)

