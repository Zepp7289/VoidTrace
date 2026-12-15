ifndef TARGET_COMPILE
    TARGET_COMPILE = aarch64-none-elf-
endif

ifndef KP_DIR
    KP_DIR = ../KernelPatch
endif

CC = $(TARGET_COMPILE)gcc

INCLUDE_DIRS := include patch/include linux/include linux/arch/arm64/include
INCLUDE_FLAGS := $(addprefix -I$(KP_DIR)/kernel/,$(INCLUDE_DIRS))

override CFLAGS += -std=gnu11 -nostdinc -fno-builtin -mgeneral-regs-only -ffixed-x18
override CFLAGS += -fno-pic -fno-pie -fno-stack-protector -fno-strict-aliasing
override CFLAGS += -fno-asynchronous-unwind-tables -fno-unwind-tables

all: voidtrace.kpm

voidtrace.kpm: voidtrace.o fastlz.o
	${CC} -r -o $@ $^

voidtrace.o: voidtrace.c voidtrace.h fastlz.h
	${CC} $(CFLAGS) $(INCLUDE_FLAGS) -c -O2 -o $@ $<

fastlz.o: fastlz.c fastlz.h
	${CC} $(CFLAGS) $(INCLUDE_FLAGS) -DFASTLZ_USE_MEMMOVE=0 -c -O2 -o $@ $<

ifeq ($(OS),Windows_NT)
    RM = del /f /q
else
    RM = rm -f
endif

.PHONY: clean

clean:
	$(RM) *.o *.kpm
