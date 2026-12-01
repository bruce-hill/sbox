PREFIX=~/.local
CONFIG_DIR=$(or $(XDG_CONFIG_HOME),$(HOME)/.config)/sbox

all:

check:
	shellcheck sbox

# Existing config files are never overwritten
install: sbox
	cp sbox $(PREFIX)/bin/
	mkdir -p $(CONFIG_DIR)
	cp -r --update=none config/. $(CONFIG_DIR)/
