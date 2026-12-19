.PHONY: all clean dump test test-cli install
.DEFAULT_GOAL := all

SRC_DIR := src
INCLUDE_FILES := $(wildcard $(SRC_DIR)/*.sh)
MIRROR_DIR := $(SRC_DIR)/mirrors
TEMPLATE_FILE := $(SRC_DIR)/main.sh
MIRROR_FILES := $(wildcard $(MIRROR_DIR)/*)
OTHER_FILES := $(SRC_DIR)/config.cfg
OUT_DIR := output
OUT_FILE := $(OUT_DIR)/hustmirror-cli
OUT_MIRROR_DIR := $(OUT_DIR)/mirrors
OUT_MIRROR_FILES := $(patsubst $(MIRROR_DIR)/%,$(OUT_MIRROR_DIR)/%,$(MIRROR_FILES))
PREFIX := /usr/local
DPREFIX := $(DESTDIR)$(PREFIX)
INSTALL_DIR := $(DPREFIX)/bin/
MAN_PAGE := docs/hustmirror-cli.1
MAN1_DIR := $(DPREFIX)/share/man/man1/

all: $(OUT_FILE)
	@echo "Done, object script is $(OUT_FILE)."

test: test-cli
	@tests/test.sh

test-cli: $(OUT_FILE)
	@tests/cli.sh
	@sh tests/cli-mirror-names.sh

install: $(OUT_FILE) $(MAN_PAGE)
	@mkdir -p "$(INSTALL_DIR)" "$(MAN1_DIR)"
	@cp "$(OUT_FILE)" "$(INSTALL_DIR)"
	@cp "$(MAN_PAGE)" "$(MAN1_DIR)"

$(OUT_FILE): $(TEMPLATE_FILE) $(OUT_MIRROR_FILES) $(INCLUDE_FILES) $(OTHER_FILES)
	@mkdir -p $(OUT_DIR)
	@echo "Process $<"
	@scripts/template-instantiate.py $< > $@.tmp
	@grep -E -v "vim:.+:" $@.tmp > $@
	@rm $@.tmp
	@chmod +x $@

$(OUT_MIRROR_FILES): $(OUT_MIRROR_DIR)/%: $(MIRROR_DIR)/%
	@echo "Process $<"
	@mkdir -p $(OUT_MIRROR_DIR)
	@scripts/gen-mirror.py $< > $@.tmp
	@mv $@.tmp $@

clean:
	@rm -rf $(OUT_DIR)
	@echo "Cleaned."

clean-test-log:
	@rm -rf tests/log
	@echo "Cleaned."

# used for debug Makefile
dump:
	$(foreach v, \
		$(shell echo "$(filter-out .VARIABLES,$(.VARIABLES))" | tr ' ' '\n' | sort), \
		$(info $(shell printf "%-20s" "$(v)")= $(value $(v))) \
	)

# vim: set noexpandtab ts=4 sw=4 ft=make:
