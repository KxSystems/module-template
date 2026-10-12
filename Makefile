CC       ?= cc
CLIB_SRC := clib/example.c
CLIB_DIR := clib
OUT_DIR  := out/kx
WARN     := -Wall -Wextra

CC_TARGET := $(shell $(CC) -dumpmachine)

# Windows build: native (OS=Windows_NT) or cross-compiled with MinGW
ifneq (,$(or $(filter Windows_NT,$(OS)),$(findstring mingw,$(CC_TARGET))))
    CLIB_NAME := clib.wi64.dll
    CFLAGS    := -shared
    QLIB      := libq.a
    LDFLAGS   := -L. -l:libq.a
else
    UNAME_S := $(shell uname -s)
    UNAME_M := $(shell uname -m)
    ifneq (,$(filter $(UNAME_M),arm64 aarch64))
        ARCH_TAG := a64
    else
        ARCH_TAG := i64
    endif
    ifeq ($(UNAME_S),Darwin)
        CLIB_NAME := clib.m$(ARCH_TAG).so
        CFLAGS    := -fPIC -shared
        LDFLAGS   := -undefined dynamic_lookup
    else
        CLIB_NAME := clib.l$(ARCH_TAG).so
        CFLAGS    := -fPIC -shared
        LDFLAGS   :=
        # On x86-64 Linux, pin glibc symbols to their old (2.17) versions so the
        # library also loads on systems with an older glibc.
        ifeq ($(ARCH_TAG),i64)
            GLIBC_HDR := force_link_glibc_2.17.h
            CFLAGS    += -static-libgcc -include $(GLIBC_HDR)
        endif
        # Linux-only coverage build (make DEBUG=1); not for distribution.
        ifneq (,$(filter-out 0,$(DEBUG)))
            CFLAGS  += -g3 -O0 -fno-inline --coverage
            LDFLAGS += --coverage
        endif
    endif
endif

CLIB := $(CLIB_DIR)/$(CLIB_NAME)

.PHONY: all install clean

all: $(CLIB)

$(CLIB): $(CLIB_SRC) $(QLIB) $(GLIBC_HDR)
	$(CC) $(WARN) $(CFLAGS) -o $@ $< $(LDFLAGS)

install: all
	mkdir -p $(OUT_DIR)
	cp -r myModule $(OUT_DIR)/
	cp $(CLIB) $(OUT_DIR)/myModule

clean:
	rm -f $(wildcard $(CLIB_DIR)/*.so) $(wildcard $(CLIB_DIR)/*.dll) $(wildcard $(CLIB_DIR)/*.gcno) $(wildcard $(CLIB_DIR)/*.gcda) q.def libq.a
	rm -rf $(OUT_DIR)

ifneq ($(QLIB),)
DLLTOOL ?= $(shell $(CC) -print-prog-name=dlltool)
NM      ?= $(shell $(CC) -print-prog-name=nm)

q.def: q.lib
	echo 'LIBRARY q.exe' > $@; echo EXPORTS >> $@; $(NM) -p $< | grep 'T [a-zA-Z]' | sed 's/0* T //' >> $@

$(QLIB): q.def
	$(DLLTOOL) -l $@ -d $<
endif
