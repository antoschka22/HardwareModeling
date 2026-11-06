# simple_flow.mk — User Manual

[`simple_flow.mk`](simple_flow.mk) is the shared Makefile infrastructure for all lib cores and tasks in this repository.
It provides a unified interface for compiling and simulating VHDL designs with both **GHDL** and **Questa/ModelSim**, built around a *testcase* system that can run multiple independent simulation scenarios from a single `Makefile`.

It must always be included at the **end** of your `Makefile`, after all variables have been set:

```makefile
include ../../util/simple_flow.mk
```

---

## Required Variables

### `VHDL_FILES`
A space-separated (or `\`-continued) list of VHDL source files to compile.
**Order matters** — files are compiled in the order they appear, so dependencies between design units must be respected!

```makefile
VHDL_FILES = \
    src/math_pkg.vhd \
    src/my_entity.vhd \
    tb/my_tb.vhd
```

---

## Testcase System

Each simulation scenario is called a *testcase*. Testcases are declared by adding their identifier to the `TESTCASES` list and setting per-testcase variables using that identifier as a prefix.
In the following we will refer to the identifier of some testcase as `<ID>`.

### Declaring Testcases

For example, below we add the two test cases `FOO` and `BAR`:

```makefile
TESTCASES += FOO BAR
```

By convention, identifiers are uppercase. The testcase name (used in targets and output directories) defaults to the lowercase version of the identifier, but can be overridden with `<ID>_NAME`.

### Per-Testcase Variables

| Variable | Required | Description |
|---|---|---|
| `<ID>_TB` | yes | Name of the VHDL testbench entity (or configuration) to simulate |
| `<ID>_NAME` | no | Name used in targets and output dirs (default: lowercase of `<ID>`) |
| `<ID>_DESCRIPTION` | no | Human-readable description shown by `make info` |
| `<ID>_GENERICS` | no | Generics passed to the simulator as `"KEY=VALUE,KEY=VALUE"` (see below) |
| `<ID>_SIM_PRE_CMD` | no | Shell command executed in the simulation output directory **before** simulation |
| `<ID>_SIM_POST_CMD` | no | Shell command executed in the simulation output directory **after** simulation |
| `<ID>_SIM_VHDL_FILES` | no | Additional VHDL files compiled only for this testcase (not into the shared build) |
| `<ID>_DEPENDENCIES` | no | Make targets that must be built before this testcase runs |
| `<ID>_EXPECT_FAILURE` | no | Set to `1` if the testcase must produce at least one VHDL report/assertion error to pass |
| `<ID>_VSIM_WAVE_FILE` | no | Questa/ModelSim `.do` wave file loaded in GUI mode |
| `<ID>_GTK_WAVE_FILE` | no | GTKWave `.gtkw` file loaded after a GHDL GUI simulation |

### Specifying Generics

Generics are specified as a comma-separated list of `KEY=VALUE` pairs — no simulator-specific flags are required.
For example, this sets the `WIDTH`/`DEPTH` generics of the `FOO` testcase's testbench to `16`/`8`:

```makefile
FOO_GENERICS="WIDTH=16,DEPTH=8"
```

The infrastructure translates this to the appropriate simulator flags automatically.

You can also override or add generics for a single invocation on the command line using the `GENERICS` variable:

```
make default_gsim GENERICS="WIDTH=32,DEPTH=4"
```

This is useful for quick experiments without creating a dedicated testcase.

### Example

The following example defines two testcases where the same testbench is used, but the testcases use different values for the testbench's `WIDTH` generic:

```makefile
TESTCASES += DEFAULT BYTE_MODE

DEFAULT_TB=my_tb
DEFAULT_DESCRIPTION="Default testcase"
DEFAULT_GENERICS="WIDTH=16"

BYTE_MODE_TB=my_tb
BYTE_MODE_DESCRIPTION="Run with 8-bit data width"
BYTE_MODE_GENERICS="WIDTH=8"
```

### Disabling Testcases

Set `DISABLED_TESTCASES` to a space-separated list of identifiers to exclude from the build.
Disabled testcases produce no Make targets and are skipped by `gsim_all`/`vsim_all`.

```makefile
DISABLED_TESTCASES := LOAD_USE_HAZARD FWD_BASIC
```

This is evaluated before any rules are generated, so disabled cases leave no trace in the Makefile.

### Generating Testcases Programmatically

Use `$(eval $(call ...))` to avoid repetition when many similar testcases are needed:

```makefile
define def_tc
$(1)_TB=my_tb
$(1)_GENERICS="MODE=$(1)"
TESTCASES += $(1)
endef
$(foreach tc, MODE_A MODE_B MODE_C, $(eval $(call def_tc,$(tc))))
```

---

## Targets

### Compilation

| Target | Description |
|---|---|
| `make gcompile` | Compile all `VHDL_FILES` with GHDL |
| `make vcompile` | Compile all `VHDL_FILES` with Questa/ModelSim |

Compilation output goes into `build/ghdl/` and `build/vsim/` respectively.

### Per-Testcase Simulation

For each testcase `<ID>` with name `<name>` the following targets are generated:

| Target | Description |
|---|---|
| `make <name>_gsim` | Compile with GHDL and run `<name>` in batch mode |
| `make <name>_gsim_gui` | Compile with GHDL, run, dump waveform, open GTKWave |
| `make <name>_vsim` | Compile with Questa/ModelSim and run `<name>` in batch mode |
| `make <name>_vsim_gui` | Compile with Questa/ModelSim and open GUI with optional wave file |
| `make <name>_info` | Print all variable settings for `<name>` |

### Shorthand Targets

These operate on the **first** testcase listed in `TESTCASES`:

| Target | Description |
|---|---|
| `make gsim` | Run the **first** testcase with GHDL |
| `make gsim_gui` | Run the **first** testcase with GHDL in GUI mode |
| `make vsim` | Run the **first** testcase with Questa/ModelSim |
| `make vsim_gui` | Run the **first** testcase with Questa/ModelSim in GUI mode |

### Running All Testcases

These targets run **all** testcases in `TESTCASES` in batch mode and only output PASSED/FAILED as a summary:

| Target | Description |
|---|---|
| `make gsim_all` | Run all testcases with GHDL |
| `make vsim_all` | Run all testcases with Questa/ModelSim |

### Miscellaneous

| Target | Description |
|---|---|
| `make info` | List all available testcases |
| `make clean` | Remove `build/`, `sim/`, and any paths in `CLEAN_FILES` / `CLEAN_DIRS` |

---

## Simulation Output and Error Detection

Each testcase gets its own output directory under `sim/ghdl/<name>/` or `sim/vsim/<name>/`. It contains:

- `sim_log` — full simulation output
- `errors` — lines matching error patterns (non-empty → testcase failed)
- `warnings` — lines matching warning patterns
- `expected_errors` — error lines that were expected (only populated when `<ID>_EXPECT_FAILURE=1`, empty otherwise)

After each testcase, `simple_flow.mk` prints `[PASSED]` or `[FAILED]` based on whether the errors log is empty.

For testcases with `<ID>_EXPECT_FAILURE=1`, VHDL report/assertion errors are moved from `errors` to `expected_errors`. The testcase passes if at least one such error was produced (i.e., `expected_errors` is non-empty) and no other unexpected errors remain.

---

## Cleaning Up

Add files or directories to be removed by `make clean`:

```makefile
CLEAN_FILES += generated_file.vhd
CLEAN_DIRS  += generated_dir
```

The directories `build/` and `sim/` are always cleaned.

---

## The `inc.mk` Pattern

Cores intended to be used as dependencies by other cores or tasks expose an `inc.mk` file. It appends the core's source files to `VHDL_FILES` and includes its own dependencies' `inc.mk` files. A guard variable prevents double-inclusion.

```makefile
# exercises/lib/mycore/inc.mk
ifndef MYCORE_INC_MK
MYCORE_INC_MK=1

include $(LIB)/otherdep/inc.mk

VHDL_FILES += \
    $(LIB)/mycore/src/mycore_pkg.vhd \
    $(LIB)/mycore/src/mycore.vhd \
    $(LIB)/mycore/src/mycore_arch_ref.vhd

endif
```

Consumers set `LIB` to the path of the `lib/` directory and include the desired cores before including `simple_flow.mk` and adding design's files to `VHDL_FILES`:

```makefile
LIB = ../../lib
include $(LIB)/mycore/inc.mk

VHDL_FILES += src/my_design.vhd tb/my_tb.vhd

TESTCASES += DEFAULT
DEFAULT_TB = my_tb

include ../../util/simple_flow.mk
```

---
