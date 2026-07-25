PREFIX ?= /usr/local
DESTDIR ?=

.PHONY: all install uninstall png validate clean

all: validate

install:
	@sh install.sh --prefix $(PREFIX)

uninstall:
	@sh uninstall.sh $(PREFIX)

png:
	@sh build-png.sh Fuleco       "#f1f1e3"
	@sh build-png.sh Fuleco-Light "#14140e"

validate:
	@sh validate.sh

clean:
	@rm -rf Fuleco/16x16 Fuleco/22x22 Fuleco/24x24 Fuleco/32x32 Fuleco/48x48 Fuleco/64x64
	@rm -rf Fuleco-Light/16x16 Fuleco-Light/22x22 Fuleco-Light/24x24 Fuleco-Light/32x32 Fuleco-Light/48x48 Fuleco-Light/64x64
