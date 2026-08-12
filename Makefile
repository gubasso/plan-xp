# plan-xp — GNU-conventional install targets.
#
# Every path is written $(DESTDIR)$(variable) so a staged install into an empty
# directory and a real install into a prefix are the same code path. That is what
# makes `make install DESTDIR=$(mktemp -d)` a test rather than a special case.
#
# lib/ and libexec/ are namespaced under the program name because a shared prefix
# holds every package's files in one directory, and an unnamespaced core.sh would
# collide with the next project's.

SHELL = /bin/sh

PREFIX ?= /usr/local
DESTDIR ?=

exec_prefix ?= $(PREFIX)
bindir      ?= $(exec_prefix)/bin
libdir      ?= $(PREFIX)/lib
libexecdir  ?= $(PREFIX)/libexec
datarootdir ?= $(PREFIX)/share
datadir     ?= $(datarootdir)
mandir      ?= $(datarootdir)/man
man1dir     ?= $(mandir)/man1
completiondir ?= $(datarootdir)/bash-completion/completions

PROGRAM  = plan
PROJECT  = plan-xp
VERSION := $(shell tr -d '[:space:]' < VERSION)

INSTALL         = install
INSTALL_PROGRAM = $(INSTALL) -m 0755
INSTALL_DATA    = $(INSTALL) -m 0644

LIB_FILES     = lib/helpers.sh lib/loader.sh lib/core.sh
COMMAND_FILES = $(wildcard libexec/commands/cmd_*.sh)

# The manifest is what `uninstall` reads. Nothing is removed that was not
# recorded as installed, so an uninstall can never delete a file this project
# did not put there.
MANIFEST = $(DESTDIR)$(datadir)/$(PROJECT)/install-manifest.txt

.PHONY: all build man install uninstall user-install dist check clean

all: build

build: man

man: man/$(PROGRAM).1

man/$(PROGRAM).1: man/$(PROGRAM).1.scd
	scdoc < $< > $@

install: man
	$(INSTALL) -d $(DESTDIR)$(bindir)
	$(INSTALL) -d $(DESTDIR)$(libdir)/$(PROJECT)
	$(INSTALL) -d $(DESTDIR)$(libexecdir)/$(PROJECT)/commands
	$(INSTALL) -d $(DESTDIR)$(datadir)/$(PROJECT)
	$(INSTALL) -d $(DESTDIR)$(man1dir)
	$(INSTALL) -d $(DESTDIR)$(completiondir)
	$(INSTALL_PROGRAM) bin/$(PROGRAM) $(DESTDIR)$(bindir)/$(PROGRAM)
	$(INSTALL_PROGRAM) bin/check-plan $(DESTDIR)$(bindir)/check-plan
	$(INSTALL_DATA) $(LIB_FILES) $(DESTDIR)$(libdir)/$(PROJECT)/
	$(INSTALL_DATA) $(COMMAND_FILES) $(DESTDIR)$(libexecdir)/$(PROJECT)/commands/
	$(INSTALL_DATA) VERSION $(DESTDIR)$(datadir)/$(PROJECT)/VERSION
	cp -R share/schema share/init share/example $(DESTDIR)$(datadir)/$(PROJECT)/
	chmod -R a+rX $(DESTDIR)$(datadir)/$(PROJECT)
	$(INSTALL_DATA) man/$(PROGRAM).1 $(DESTDIR)$(man1dir)/$(PROGRAM).1
	$(INSTALL_DATA) completions/$(PROGRAM).bash $(DESTDIR)$(completiondir)/$(PROGRAM)
	@printf '%s\n' \
		'$(bindir)/$(PROGRAM)' \
		'$(bindir)/check-plan' \
		'$(man1dir)/$(PROGRAM).1' \
		'$(completiondir)/$(PROGRAM)' > $(MANIFEST)
	@printf '%s\n' '$(libdir)/$(PROJECT)' '$(libexecdir)/$(PROJECT)' '$(datadir)/$(PROJECT)' \
		>> $(MANIFEST)
	@echo "installed $(PROJECT) $(VERSION) under $(DESTDIR)$(PREFIX)"

# Symmetric with install and driven only by the manifest. Directories are removed
# last and only the ones this project owns; the shared prefix is never touched.
uninstall:
	@if [ ! -f "$(MANIFEST)" ]; then \
		echo "no manifest at $(MANIFEST); nothing to uninstall"; \
		exit 0; \
	fi
	@while IFS= read -r entry; do \
		[ -n "$$entry" ] || continue; \
		target="$(DESTDIR)$$entry"; \
		if [ -d "$$target" ]; then rm -rf -- "$$target"; \
		elif [ -e "$$target" ]; then rm -f -- "$$target"; fi; \
	done < "$(MANIFEST)"
	@rm -f -- "$(MANIFEST)"
	@rmdir -- "$(DESTDIR)$(datadir)/$(PROJECT)" 2>/dev/null || true
	@echo "uninstalled $(PROJECT) from $(DESTDIR)$(PREFIX)"

# XDG-aware per-user install, so a reader can try the program without root.
user-install:
	$(MAKE) install PREFIX="$${XDG_DATA_HOME:-$$HOME/.local}"

dist: man
	@mkdir -p dist
	@tar --exclude-vcs --exclude=dist --exclude=result \
		-czf dist/$(PROJECT)-$(VERSION).tar.gz \
		bin lib libexec share completions man test Makefile VERSION \
		README.md LICENSE-MIT LICENSE-APACHE
	@echo "dist/$(PROJECT)-$(VERSION).tar.gz"

check:
	just check

clean:
	rm -f man/$(PROGRAM).1
	rm -rf dist
