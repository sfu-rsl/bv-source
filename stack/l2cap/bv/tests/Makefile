ROOT_DIR := $(patsubst %/,%, $(dir $(realpath $(lastword $(MAKEFILE_LIST)))))
FAIL_DIR := $(ROOT_DIR)/fail
GEN_DIR := $(ROOT_DIR)/generated
BUILD := $(ROOT_DIR)/build.sh

.PHONY: all pass clean

all: $(patsubst $(FAIL_DIR)/%.dfy, $(GEN_DIR)/%, $(wildcard $(FAIL_DIR)/*.dfy))

pass:
	$(MAKE) -C pass

$(GEN_DIR)/%: $(FAIL_DIR)/%.dfy $(FAIL_DIR)/%.* $(BUILD)
	@mkdir -p $@
	@$(BUILD) $(ROOT_DIR) $@ $<

clean:
	$(MAKE) -C pass $@
	rm -rf $(GEN_DIR)
