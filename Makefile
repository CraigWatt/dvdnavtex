CC ?= cc
PKG_CONFIG ?= pkg-config
CFLAGS ?= -O2 -Wall -Wextra
DVD_LIBS = $(shell $(PKG_CONFIG) --libs dvdread)
BBB_DIR ?= ../bbb_dvd_creator

.PHONY: build check_tools clean run test
build: dvdnavtex

check_tools:
	@command -v $(PKG_CONFIG) >/dev/null || { echo "Install pkg-config first" >&2; exit 1; }
	@$(PKG_CONFIG) --print-errors --exists dvdread || { echo "Install libdvdread development files (see README.md)" >&2; exit 1; }

dvdnavtex: extractor.c Makefile | check_tools
	$(CC) $(CPPFLAGS) $(CFLAGS) -std=c11 $(shell $(PKG_CONFIG) --cflags dvdread) $(LDFLAGS) -o $@ extractor.c $(DVD_LIBS) $(LDLIBS)

run: build
	@printf 'DVD directory: '; read -r dvd && ./dvdnavtex "$$dvd"

test: build
	bash tests/integration.sh "$(BBB_DIR)"

clean:
	$(RM) dvdnavtex
