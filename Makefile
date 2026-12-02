CC ?= cc
CFLAGS ?= -O2 -std=c11 -Wall -Wextra -Wpedantic
PANDOC ?= pandoc
SOURCE ?= main.c
XPIPE_VERSION ?= 0.1.0
.PHONY: man clean
all: xpipes man
xpipes: $(SOURCE)
	$(CC) $(CPPFLAGS) $(CFLAGS) -pthread $(LDFLAGS) -o $@ $< $(LDLIBS)
man: xpipes.1
xpipes.1: xpipes.1.md
	$(PANDOC) --standalone -f markdown-smart -t man $< -o $@
clean:
	$(RM) xpipes xpipes.1
