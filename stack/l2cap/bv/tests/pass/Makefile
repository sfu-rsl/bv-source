ROOT_DIR := $(patsubst %/,%, $(dir $(realpath $(lastword $(MAKEFILE_LIST)))))
SRCS := $(wildcard $(ROOT_DIR)/*.dfy)
OUT := generated.cpp
OUT_PARTIAL := generated_partial.cpp
OUT_DIR := $(ROOT_DIR)/generated
TARGET := $(OUT_DIR)/$(OUT)

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(SRCS)
	if [ ! -d $(OUT_DIR) ]; then mkdir $(OUT_DIR); fi
	$(ROOT_DIR)/../../dafny.sh $@ $(OUT_DIR)/$(OUT_PARTIAL) $^
	-rm $(OUT_DIR)/DafnyRuntime.h
	sed -i -e '/#include "the_pro.h"/a #include "param_passing_fun_ptr_callback.h"' $@ # TODO: whenever this explicit `#include` is removed, then the corresponding directory of the included file in `local_include_dirs` in system/bt/stack/Android.bp may need to be removed as well

clean:
	rm -rf $(OUT_DIR)
