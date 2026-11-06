
LIB=..
include inc.mk

VHDL_FILES += \
	tb/fifo_1c1r1w_tb.vhd \
	tb/dp_ram_2c2rw_tb.vhd

TESTCASES += DP_RAM_2C2RW FIFO_1C1R1W

DP_RAM_2C2RW_NAME=dp_ram_2c2rw
DP_RAM_2C2RW_TB=dp_ram_2c2rw_tb

FIFO_1C1R1W_NAME=fifo_1c1r1w
FIFO_1C1R1W_TB=fifo_1c1r1w_tb
FIFO_1C1R1W_VSIM_WAVE_FILE=wave/fifo_1c1r1w_wave.do


include ../../util/simple_flow.mk

