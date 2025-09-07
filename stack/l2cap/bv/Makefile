ROOT_DIR := $(patsubst %/,%, $(dir $(realpath $(lastword $(MAKEFILE_LIST)))))
SRCS := $(shell find $(ROOT_DIR)/src -name *.dfy)
OUT := generated.cpp
OUT_PARTIAL := generated_partial.cpp
OUT_DIR := $(ROOT_DIR)/generated
TARGET := $(OUT_DIR)/$(OUT)
TESTS_DIR := $(ROOT_DIR)/tests

.PHONY: all tests clean

all: $(TARGET)

tests:
	$(MAKE) -C $(TESTS_DIR)

$(TARGET): $(SRCS)
	if [ ! -d $(OUT_DIR) ]; then mkdir $(OUT_DIR); fi
	$(ROOT_DIR)/dafny.sh $@ $(OUT_DIR)/$(OUT_PARTIAL) $^
	-rm $(OUT_DIR)/DafnyRuntime.h
	$(MAKE) -C $(TESTS_DIR) pass

clean:
	$(MAKE) -C $(TESTS_DIR) $@
	rm -rf $(OUT_DIR)
