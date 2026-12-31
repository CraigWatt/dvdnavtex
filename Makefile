PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
MANDIR ?= $(PREFIX)/share/man
VERSION := $(shell cat VERSION)
VERSION_FLAG = -DDVDNAVTEX_VERSION='"$(VERSION)"'

TARGET := dvdnavtex
CC ?= cc
PKG_CONFIG ?= pkg-config
CFLAGS ?= -O2 -Wall -Wextra
DVD_LIBS = $(shell $(PKG_CONFIG) --libs dvdread)
BBB_DIR ?= ../bbb_dvd_creator

.PHONY: build check_tools clean run test install coverage
build: $(TARGET)

check_tools:
	@command -v $(PKG_CONFIG) >/dev/null || { echo "Install pkg-config first" >&2; exit 1; }
	@$(PKG_CONFIG) --print-errors --exists dvdread || { echo "Install libdvdread development files (see README.md)" >&2; exit 1; }

$(TARGET): extractor.c VERSION Makefile | check_tools
	$(CC) $(CPPFLAGS) $(VERSION_FLAG) $(CFLAGS) -std=c11 $(shell $(PKG_CONFIG) --cflags dvdread) $(LDFLAGS) -o "$@" extractor.c $(DVD_LIBS) $(LDLIBS)

run: build
	@printf 'DVD directory: '; read -r dvd && ./dvdnavtex "$$dvd"

test: build
	bash tests/integration.sh "$(BBB_DIR)"

install: build
	install -d "$(DESTDIR)$(BINDIR)" "$(DESTDIR)$(MANDIR)/man1"
	install -m 755 dvdnavtex "$(DESTDIR)$(BINDIR)/dvdnavtex"
	install -m 644 docs/dvdnavtex.1 "$(DESTDIR)$(MANDIR)/man1/dvdnavtex.1"

coverage: check_tools
	bash scripts/coverage.sh "$(BBB_DIR)"

clean:
	$(RM) dvdnavtex
