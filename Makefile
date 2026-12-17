# ============================================================
# SystemVerilog / Verilator build system
#
# Author:
#   Syed Zakria Ibrahim
#   Software Engineer | Embedded Systems & Digital Design
#   GitHub:   https://github.com/zakriax
#   LinkedIn: https://www.linkedin.com/in/syed-zakria-ibrahim-b36b42195/
#   Email:    zakria.ibrahim.official@gmail.com
#
# Usage:
#   make TOP=<top_module> SRCS="<file1.sv> <file2.sv> ... <testbench.sv>"
#
# Example:
#   make TOP=tb_counter SRCS="counter/counter.sv counter/tb_counter.sv"
#
# Rules:
#   - SRCS paths are relative to the folder containing this Makefile.
#   - The LAST file in SRCS must be the testbench.
#
# Targets:
#   all (default)  build + run + generate .gtkw + open GTKWave
#   build          Verilator generation + C++ compile/link only
#   run            build, then run simulation
#   gtkw           run, then generate GTKWave save file (no viewer)
#   wave           same as all
#   clean          remove obj_dir_<TOP>, <TOP>.vcd and <TOP>.gtkw
#   help           show this text
#
# Requirements:
#   OSS CAD Suite (Verilator, GTKWave)
#   MSYS2 (GNU Make, G++, AWK)
# ============================================================


# ------------------------------------------------------------
# Terminal colors
# ------------------------------------------------------------
ESC := $(shell printf '\033')

ifeq ($(strip $(NO_COLOR)),)
RESET   := $(ESC)[0m
BOLD    := $(ESC)[1m
DIM     := $(ESC)[2m

RED     := $(ESC)[31m
GREEN   := $(ESC)[32m
YELLOW  := $(ESC)[33m
BLUE    := $(ESC)[34m
MAGENTA := $(ESC)[35m
CYAN    := $(ESC)[36m
WHITE   := $(ESC)[37m
else
RESET   :=
BOLD    :=
DIM     :=

RED     :=
GREEN   :=
YELLOW  :=
BLUE    :=
MAGENTA :=
CYAN    :=
WHITE   :=
endif


# ------------------------------------------------------------
# User-configurable tool locations
# ------------------------------------------------------------
OSS_CAD_ROOT   ?= C:/PROGRA~1/oss-cad-suite
MSYS_ROOT      ?= C:/msys64

VERILATOR      ?= $(OSS_CAD_ROOT)/bin/verilator_bin.exe
GTKWAVE        ?= $(OSS_CAD_ROOT)/bin/gtkwave.exe

export VERILATOR_ROOT := $(OSS_CAD_ROOT)/share/verilator


# PATH format depends on the make flavour:
#   MinGW / native make : ';' separated, C:/ style entries
#   MSYS2 make          : ':' separated, POSIX-style entries

ifeq ($(findstring ;,$(PATH)),;)
export PATH := $(MSYS_ROOT)/ucrt64/bin;$(MSYS_ROOT)/usr/bin;$(OSS_CAD_ROOT)/bin;$(OSS_CAD_ROOT)/lib;$(PATH)
else
posix = $(shell cygpath -u "$(1)" 2>/dev/null || echo "$(1)")
export PATH := $(call posix,$(MSYS_ROOT)/ucrt64/bin):$(call posix,$(MSYS_ROOT)/usr/bin):$(call posix,$(OSS_CAD_ROOT)/bin):$(call posix,$(OSS_CAD_ROOT)/lib):$(PATH)
endif


# ------------------------------------------------------------
# Verilator configuration
# ------------------------------------------------------------
VFLAGS := --cc --main --exe --timing --trace -Wall -Wno-DECLFILENAME

.DEFAULT_GOAL := all
.PHONY: all build run gtkw wave clean help check-tools


# ------------------------------------------------------------
# Help
# ------------------------------------------------------------
help:
	@printf '%s\n' "$(BOLD)$(CYAN)SystemVerilog / Verilator Build System$(RESET)"
	@printf '\n'
	@printf '%s\n' "$(BOLD)Usage:$(RESET)"
	@printf '  make [target] TOP=<top_module> SRCS="<files...> <testbench>"\n'
	@printf '\n'
	@printf '%s\n' "$(BOLD)Available targets:$(RESET)"
	@printf '  all     Build, run simulation, generate waveform and open GTKWave\n'
	@printf '  build   Build simulation executable only\n'
	@printf '  run     Build and run simulation\n'
	@printf '  gtkw    Run simulation and generate GTKWave save file\n'
	@printf '  wave    Same as all\n'
	@printf '  clean   Remove generated build and waveform files\n'
	@printf '  help    Display this help message\n'
	@printf '\n'
	@printf '%s\n' "$(YELLOW)Note: The last file in SRCS must be the testbench.$(RESET)"


ifneq ($(filter help,$(MAKECMDGOALS)),help)


# ------------------------------------------------------------
# Argument validation
# ------------------------------------------------------------
ifeq ($(strip $(TOP)),)
$(error TOP is not set. Example: make TOP=tb_counter SRCS="counter.sv tb_counter.sv")
endif

ifeq ($(strip $(SRCS)),)
$(error SRCS is not set. Example: make TOP=tb_counter SRCS="counter.sv tb_counter.sv")
endif

# Fail early if a source file is missing
$(foreach f,$(SRCS),$(if $(wildcard $(f)),,$(error Source file not found: "$(f)" (paths are relative to $(CURDIR)))))


# ------------------------------------------------------------
# Paths
# ------------------------------------------------------------
PROJECT_DIR := $(shell cygpath -m "$(CURDIR)" 2>/dev/null || echo "$(CURDIR)")

TB_FILE     := $(lastword $(SRCS))
TB_DIR      := $(patsubst %/,%,$(dir $(PROJECT_DIR)/$(TB_FILE)))

BUILD_DIR   := $(TB_DIR)/obj_dir_$(TOP)
VCD_FILE    := $(TB_DIR)/$(TOP).vcd
GTKW_FILE   := $(TB_DIR)/$(TOP).gtkw

VMK         := V$(TOP).mk
EXE         := $(BUILD_DIR)/V$(TOP).exe


# ------------------------------------------------------------
# Build information banner
#
# Displayed on every normal build invocation, even when
# Make skips stages 1-3 because existing files are up to date.
# ------------------------------------------------------------
ifeq ($(filter clean help,$(MAKECMDGOALS)),)

$(info )
$(info $(BOLD)$(CYAN)==================================================$(RESET))
$(info $(BOLD)$(CYAN)          VERILATOR BUILD SYSTEM$(RESET))
$(info $(BOLD)$(CYAN)==================================================$(RESET))
$(info )
$(info $(BOLD)Top module  :$(RESET) $(WHITE)$(TOP)$(RESET))
$(info $(BOLD)Build folder:$(RESET) $(BUILD_DIR))
$(info $(BOLD)Source files:$(RESET) $(SRCS))
$(info )
$(info $(DIM)Incremental build enabled: up-to-date stages will be skipped.$(RESET))
$(info )

endif


# ------------------------------------------------------------
# AWK program: generate GTKWave save file from VCD
# ------------------------------------------------------------
define GTKW_AWK
function fail(msg) {
  print "  \033[31m[FAILED]\033[0m " msg > "/dev/stderr"
  failed = 1
  exit 1
}

{ sub(/\r$$/, "") }

# ---------- PASS 1: top-level testbench signals + end time ----------
FNR == NR {
  if (!defs_done) {
    if ($$1 == "$$scope" && NF >= 4) { depth++; scope[depth] = $$3; next }
    if ($$1 == "$$upscope")          { if (depth > 0) depth--; next }
    if ($$1 == "$$var" && NF >= 6) {
      if (depth == 1 && scope[1] == top) { top_id[$$4] = 1; ntop++ }
      next
    }
    if ($$1 == "$$enddefinitions") { defs_done = 1; next }
  } else if ($$0 ~ /^#[0-9]+/) {
    t = substr($$0, 2) + 0
    if (t > endtime) endtime = t
  }
  next
}

# ---------- PASS 2: emit GTKWave layout ----------
FNR == 1 {
  if (!defs_done) fail("Invalid VCD file: enddefinitions section was not found.")
  if (ntop == 0)  fail("No top-level testbench signals were found in the VCD file.")

  depth = 0
  defs_done = 0

  print "[*] GTKWave Analyzer"
  print "[dumpfile] \"" vcd "\""
  print "[timestart] 0"
  printf "[timeend] %d\n", endtime
}

!defs_done {
  if ($$1 == "$$scope" && NF >= 4) { depth++; scope[depth] = $$3; next }
  if ($$1 == "$$upscope")          { if (depth > 0) depth--; next }

  if ($$1 == "$$var" && NF >= 6) {
    id = $$4
    ref = $$5
    range = ""

    if (NF >= 7 && $$6 ~ /^\[.*\]$$/) range = $$6

    sc = ""
    for (i = 1; i <= depth; i++) {
      sc = sc (i > 1 ? "." : "") scope[i]
    }

    name = (sc != "" ? sc "." ref : ref) range

    # Skip DUT signals that duplicate top-level testbench signals.
    dup = (sc != top) && (id in top_id)

    if (!dup) {
      # GTKWave expects a numeric trace color after '@'.
      if (!seen_scope || sc != last_scope) {
        print "@28"
        last_scope = sc
        seen_scope = 1
      }

      print name
      nsig++
    }

    next
  }

  if ($$1 == "$$enddefinitions") defs_done = 1
}

END {
  if (failed) exit 1

  if (nsig == 0) {
    print "  \033[31m[FAILED]\033[0m No signals were found in the VCD file." > "/dev/stderr"
    exit 1
  }

  print "  \033[32mSignals found :\033[0m " nsig > "/dev/stderr"
  print "  \033[32mVCD time range:\033[0m 0 - " endtime > "/dev/stderr"
}
endef

export GTKW_AWK


# ------------------------------------------------------------
# Tool / file checks
# ------------------------------------------------------------
check-tools:
	@test -f "$(VERILATOR)" || { printf '%s\n' "$(RED)[FAILED] Verilator executable not found: $(VERILATOR)$(RESET)"; exit 1; }
	@command -v make >/dev/null 2>&1 || { printf '%s\n' "$(RED)[FAILED] GNU Make not found.$(RESET)"; exit 1; }
	@command -v awk >/dev/null 2>&1 || { printf '%s\n' "$(RED)[FAILED] AWK not found (ships with MSYS2).$(RESET)"; exit 1; }
	@for f in $(SRCS); do \
	    test -f "$$f" || { printf '%s\n' "$(RED)[FAILED] Source file not found: $$f$(RESET)"; exit 1; }; \
	done


# ------------------------------------------------------------
# Stage [1/5]: Verilator generation
# ------------------------------------------------------------
$(BUILD_DIR)/$(VMK): $(SRCS) | check-tools
	@printf '\n%s\n' "$(BOLD)$(BLUE)[1/5] Generating C++ and Makefiles$(RESET)"
	@printf '%s\n' "$(DIM)--------------------------------------------------$(RESET)"
	@printf '%s\n' "$(YELLOW)Running Verilator...$(RESET)"
	@"$(VERILATOR)" $(VFLAGS) --top-module $(TOP) --Mdir "$(BUILD_DIR)" $(SRCS)
	@printf '%s\n' "$(GREEN)  [OK] Verilator generation completed.$(RESET)"


# ------------------------------------------------------------
# Stages [2/5] + [3/5]: Compile runtime, model and link
# ------------------------------------------------------------
$(EXE): $(BUILD_DIR)/$(VMK)
	@printf '\n%s\n' "$(BOLD)$(BLUE)[2/5] Building Verilator runtime$(RESET)"
	@printf '%s\n' "$(DIM)--------------------------------------------------$(RESET)"
	@$(MAKE) -s -C "$(BUILD_DIR)" -f $(VMK) verilated.o "OPT_GLOBAL=-O2 -w"
	@printf '%s\n' "$(GREEN)  [OK] Verilator runtime compiled.$(RESET)"
	@printf '\n%s\n' "$(BOLD)$(BLUE)[3/5] Compiling and linking simulation$(RESET)"
	@printf '%s\n' "$(DIM)--------------------------------------------------$(RESET)"
	@$(MAKE) -s -C "$(BUILD_DIR)" -f $(VMK) "OPT_GLOBAL=-O2 -w" "OPT_FAST=-Os -w"
	@test -f "$(EXE)" || { printf '%s\n' "$(RED)  [FAILED] Simulation executable was not generated: $(EXE)$(RESET)"; exit 1; }
	@printf '%s\n' "$(GREEN)  [OK] Simulation executable generated.$(RESET)"

build: $(EXE)


# ------------------------------------------------------------
# Stage [4/5]: Run simulation
# ------------------------------------------------------------
run: $(EXE)
	@printf '\n%s\n' "$(BOLD)$(MAGENTA)[4/5] Running simulation$(RESET)"
	@printf '%s\n' "$(DIM)--------------------------------------------------$(RESET)"
	@printf '\n'
	@rm -f "$(VCD_FILE)"
	@cd "$(TB_DIR)" && "$(EXE)"


# ------------------------------------------------------------
# Stage [5/5]: Generate GTKWave save file
# ------------------------------------------------------------
gtkw: run
	@printf '\n%s\n' "$(BOLD)$(MAGENTA)[5/5] Generating GTKWave waveform$(RESET)"
	@printf '%s\n' "$(DIM)--------------------------------------------------$(RESET)"
	@test -f "$(VCD_FILE)" || { printf '%s\n' "$(RED)  [FAILED] VCD waveform file not found: $(VCD_FILE)$(RESET)"; exit 1; }
	@awk -v top="$(TOP)" -v vcd="$(VCD_FILE)" "$$GTKW_AWK" "$(VCD_FILE)" "$(VCD_FILE)" > "$(GTKW_FILE).tmp" \
	    || { rm -f "$(GTKW_FILE).tmp"; exit 1; }
	@mv -f "$(GTKW_FILE).tmp" "$(GTKW_FILE)"
	@printf '%s\n' "$(GREEN)  [OK] GTKWave save file generated.$(RESET)"
	@printf '  Save file     : %s\n' "$(GTKW_FILE)"


# ------------------------------------------------------------
# Open GTKWave with automatic Zoom Fit
# ------------------------------------------------------------
wave all: gtkw
	@test -f "$(GTKWAVE)" || { printf '%s\n' "$(RED)  [FAILED] GTKWave executable not found: $(GTKWAVE)$(RESET)"; exit 1; }
	@printf '\n%s\n' "$(YELLOW)  Opening GTKWave with automatic Zoom Fit...$(RESET)"
	@rcfile="$$(mktemp)"; \
	printf '%s\n' 'do_initial_zoom_fit 1' > "$$rcfile"; \
	"$(GTKWAVE)" --rcfile "$$rcfile" "$(VCD_FILE)" "$(GTKW_FILE)" >/dev/null 2>&1 &
	@printf '\n%s\n' "$(BOLD)$(GREEN)==================================================$(RESET)"
	@printf '%s\n' "$(BOLD)$(GREEN)          BUILD COMPLETED SUCCESSFULLY$(RESET)"
	@printf '%s\n' "$(BOLD)$(GREEN)==================================================$(RESET)"
	@printf '\n'
	@printf '  $(BOLD)Top module  :$(RESET) %s\n' "$(TOP)"
	@printf '  $(BOLD)Executable  :$(RESET) %s\n' "V$(TOP).exe"
	@printf '  $(BOLD)Build folder:$(RESET) %s\n' "$(BUILD_DIR)"
	@printf '  $(BOLD)Waveform    :$(RESET) %s\n' "$(VCD_FILE)"
	@printf '\n'
	@printf '%s\n' "$(BOLD)$(GREEN)  [SUCCESS] Compilation, linking and simulation passed.$(RESET)"


# ------------------------------------------------------------
# Clean
# ------------------------------------------------------------
clean:
	@printf '\n%s\n' "$(BOLD)$(YELLOW)Cleaning generated project files...$(RESET)"
	@rm -rf "$(BUILD_DIR)" "$(VCD_FILE)" "$(GTKW_FILE)" "$(GTKW_FILE).tmp"
	@printf '%s\n' "$(GREEN)[OK] Project build files and waveforms removed.$(RESET)"


endif
