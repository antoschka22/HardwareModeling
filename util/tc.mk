ifndef TC_MK
TC_MK=1

ERROR_PATTERN?=\(postsim error\):

define tc_def_rules

$($1_NAME)_vsim: vcompile
	@make --no-print-directory _vsim\
		_TC_NAME=$($1_NAME) \
		_TC_TB=$($1_TB)\
		_TC_EXPECT_FAILURE=$($1_EXPECT_FAILURE)\
		_TC_GENERICS=$($1_GENERICS),$(GENERICS)\
		_TC_SIM_PRE_CMD="$($1_SIM_PRE_CMD)"\
		_TC_SIM_POST_CMD="$($1_SIM_POST_CMD)"\
		_TC_SIM_VHDL_FILES="$($1_SIM_VHDL_FILES)"\
		_TC_DEPENDENCIES="$($1_DEPENDENCIES)"\
		_TC_GUI=0

$($1_NAME)_vsim_gui: vcompile
	@make --no-print-directory _vsim\
		_TC_NAME=$($1_NAME) \
		_TC_TB=$($1_TB)\
		_TC_EXPECT_FAILURE=$($1_EXPECT_FAILURE)\
		_TC_GENERICS=$($1_GENERICS),$(GENERICS)\
		_TC_SIM_PRE_CMD="$($1_SIM_PRE_CMD)"\
		_TC_SIM_POST_CMD="$($1_SIM_POST_CMD)"\
		_TC_SIM_VHDL_FILES="$($1_SIM_VHDL_FILES)"\
		_TC_DEPENDENCIES="$($1_DEPENDENCIES)"\
		_TC_VSIM_WAVE_FILE=$($1_VSIM_WAVE_FILE)\
		_TC_GUI=1

$($1_NAME)_gsim: gcompile
	@make --no-print-directory _gsim \
		_TC_NAME=$($1_NAME) \
		_TC_TB=$($1_TB)\
		_TC_EXPECT_FAILURE=$($1_EXPECT_FAILURE)\
		_TC_GENERICS=$($1_GENERICS),$(GENERICS)\
		_TC_SIM_PRE_CMD="$($1_SIM_PRE_CMD)"\
		_TC_SIM_POST_CMD="$($1_SIM_POST_CMD)"\
		_TC_SIM_VHDL_FILES="$($1_SIM_VHDL_FILES)"\
		_TC_DEPENDENCIES="$($1_DEPENDENCIES)"\
		_TC_GUI=0

$($1_NAME)_gsim_gui: gcompile
	@make --no-print-directory _gsim\
		_TC_NAME=$($1_NAME) \
		_TC_TB=$($1_TB)\
		_TC_EXPECT_FAILURE=$($1_EXPECT_FAILURE)\
		_TC_GENERICS=$($1_GENERICS),$(GENERICS)\
		_TC_SIM_PRE_CMD="$($1_SIM_PRE_CMD)"\
		_TC_SIM_POST_CMD="$($1_SIM_POST_CMD)"\
		_TC_SIM_VHDL_FILES="$($1_SIM_VHDL_FILES)"\
		_TC_DEPENDENCIES="$($1_DEPENDENCIES)"\
		_TC_GTK_WAVE_FILE=$($1_GTK_WAVE_FILE)\
		_TC_GUI=1

$($1_NAME)_info:
	@printf 'General settings:\n'
	@printf '  DESCRIPTION     $(or $($1_DESCRIPTION), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
	@printf '  TB              $(or $($1_TB), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
	@printf '  EXPECT_FAILURE  $(or $($1_EXPECT_FAILURE), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
	@printf '  GENERICS        $(or $($1_GENERICS), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
	@printf '  SIM_VHDL_FILES  $(or $($1_SIM_VHDL_FILES), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
	@printf '  SIM_PRE_CMD     $(subst ','\'',$(or $($1_SIM_PRE_CMD), $(COLOR_GRAY)-empty-$(NO_COL))) \n'
	@printf '  SIM_POST_CMD    $(subst ','\'',$(or $($1_SIM_POST_CMD), $(COLOR_GRAY)-empty-$(NO_COL))) \n'
	@printf '  DEPENDENCIES    $(or $($1_DEPENDENCIES), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
	@printf 'GHDL specific settings:\n'
	@printf '  GTK_WAVE_FILE   $(or $($1_GTK_WAVE_FILE), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
	@printf 'Questa/ModelSim specific settings:\n'
	@printf '  VSIM_WAVE_FILE  $(or $($1_VSIM_WAVE_FILE), $(COLOR_GRAY)-empty-$(NO_COL)) \n'
endef

TESTCASES := $(filter-out $(DISABLED_TESTCASES), $(TESTCASES))

$(foreach tc, $(TESTCASES), $(eval $(tc)_EXPECT_FAILURE?=0)) # set the default value of EXPECT_FAILURE to 0 for all test cases
$(foreach tc, $(TESTCASES), $(eval $(tc)_NAME?=$(shell echo "$(tc)" | tr '[:upper:]' '[:lower:]'))) # set the default testcase name to the lowercase version of the test case identifier
$(foreach tc, $(TESTCASES), $(eval $(call tc_def_rules,$(tc))))

# {g,v}sim[_gui] will run the first test case in TESTCASES
ifneq ($(strip $(TESTCASES)),)
_TC_DEFAULT := $(firstword $(TESTCASES))
gsim: $($(_TC_DEFAULT)_NAME)_gsim
gsim_gui: $($(_TC_DEFAULT)_NAME)_gsim_gui
vsim: $($(_TC_DEFAULT)_NAME)_vsim
vsim_gui: $($(_TC_DEFAULT)_NAME)_vsim_gui
endif

info:
	@echo "VHDL files:"
	@for vhdl_file in $(VHDL_FILES); do \
		echo "  $$vhdl_file"; \
	done
	@echo "Available test cases (<testcase_name> [TESTCASE_IDENTIFIER]):"
	@for pair in $(foreach tc, $(TESTCASES), $($(tc)_NAME):$(tc)); do \
		printf '  %s [%s]\n' "$${pair%%:*}" "$${pair##*:}"; \
	done
	@echo "Use 'make <testcase_name>_info' to get more information about a specific test case."


list_vhdl_files:
	@for vhdl_file in $(VHDL_FILES); do \
		echo "$$vhdl_file"; \
	done

gsim_all:
	@make --no-print-directory --silent _gsim_all

_gsim_all: $(foreach tc, $(TESTCASES), $($(tc)_NAME)_gsim)

vsim_all:
	@make --no-print-directory --silent _vsim_all

_vsim_all: $(foreach tc, $(TESTCASES), $($(tc)_NAME)_vsim)

CLEAN_DIRS+=sim build

endif
