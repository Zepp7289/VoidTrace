ifndef TARGET_COMPILE
    TARGET_COMPILE = aarch64-none-elf-
endif

ifndef KP_DIR
    KP_DIR = ../KernelPatch
endif


CC = $(TARGET_COMPILE)gcc
LD = $(TARGET_COMPILE)ld

MODULE_NAME := voidtrace

INCLUDE_DIRS := . include patch/include linux/include linux/arch/arm64/include linux/tools/arch/arm64/include

INCLUDE_FLAGS := $(foreach dir,$(INCLUDE_DIRS),-I$(KP_DIR)/kernel/$(dir))

override CFLAGS += -std=gnu11 -nostdinc -fno-builtin -mgeneral-regs-only -ffixed-x18
override CFLAGS += -fno-pic -fno-pie -fno-stack-protector -fno-strict-aliasing
override CFLAGS += -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions
override CFLAGS += -DFASTLZ_USE_MEMMOVE=0

objs := $(MODULE_NAME).o fastlz.o

all: $(MODULE_NAME).kpm

$(MODULE_NAME).kpm: ${objs}
	${CC} -r -o $@ $^

%.o: %.c
	${CC} $(CFLAGS) $(INCLUDE_FLAGS) -c -O2 -o $@ $<

ifeq ($(OS),Windows_NT)
    RM = del /f /q
else
    RM = rm -f
endif

.PHONY: clean

clean:
	$(RM) *.o *.kpm