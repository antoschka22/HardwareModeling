ifndef MEM_INC_MK
MEM_INC_MK=1

include $(LIB)/math/inc.mk

VHDL_FILES += \
	$(LIB)/mem/src/mem_pkg.vhd \
	$(LIB)/mem/src/dp_ram_1c1r1w.vhd \
	$(LIB)/mem/src/dp_ram_2c2rw.vhd \
	$(LIB)/mem/src/dp_ram_2c2rw_byteen.vhd \
	$(LIB)/mem/src/fifo_1c1r1w.vhd \
	$(LIB)/mem/src/fifo_1c1r1w_fwft.vhd

endif
