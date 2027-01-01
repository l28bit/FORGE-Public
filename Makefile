# FORGE reference application install rules.
# Used by RPM, DEB, Nix, and local qualification builds.

PREFIX ?= /usr
BINDIR ?= $(PREFIX)/bin
LIBDIR ?= $(PREFIX)/share/forge-ref/lib
DATADIR ?= $(PREFIX)/share/forge-ref
MANDIR ?= $(PREFIX)/share/man/man1
SYSCONFDIR ?= /etc/forge-ref
DESTDIR ?=
PYTHON ?= python3
VERSION := $(shell tr -d '[:space:]' < VERSION)

.PHONY: all build check install clean dist

all: build

build:
	$(PYTHON) -m compileall -q src/forge_ref

check:
	FORGE_REF_ALLOW_SOURCE=1 FORGE_REF_CONFIG="$(CURDIR)/config/config.ini" \
		PYTHONPATH="$(CURDIR)/src" $(PYTHON) src/bin/forge-ref version
	FORGE_REF_ALLOW_SOURCE=1 FORGE_REF_CONFIG="$(CURDIR)/config/config.ini" \
		PYTHONPATH="$(CURDIR)/src" $(PYTHON) src/bin/forge-ref validate
	FORGE_REF_ALLOW_SOURCE=1 FORGE_REF_CONFIG="$(CURDIR)/config/config.ini" \
		PYTHONPATH="$(CURDIR)/src" $(PYTHON) src/bin/forge-ref health
	PYTHONPATH="$(CURDIR)/src" $(PYTHON) tests/unit/run_unit_tests.py

install:
	install -d $(DESTDIR)$(BINDIR)
	install -d $(DESTDIR)$(LIBDIR)/forge_ref
	install -d $(DESTDIR)$(DATADIR)
	install -d $(DESTDIR)$(MANDIR)
	install -d $(DESTDIR)$(SYSCONFDIR)
	install -m 0755 src/bin/forge-ref $(DESTDIR)$(BINDIR)/forge-ref
	install -m 0644 src/forge_ref/__init__.py $(DESTDIR)$(LIBDIR)/forge_ref/__init__.py
	install -m 0644 src/forge_ref/cli.py $(DESTDIR)$(LIBDIR)/forge_ref/cli.py
	install -m 0644 src/forge_ref/config.py $(DESTDIR)$(LIBDIR)/forge_ref/config.py
	install -m 0644 src/forge_ref/health.py $(DESTDIR)$(LIBDIR)/forge_ref/health.py
	install -m 0644 src/forge_ref/version.py $(DESTDIR)$(LIBDIR)/forge_ref/version.py
	install -m 0644 VERSION $(DESTDIR)$(DATADIR)/VERSION
	install -m 0644 man/forge-ref.1 $(DESTDIR)$(MANDIR)/forge-ref.1
	install -m 0644 config/config.ini $(DESTDIR)$(SYSCONFDIR)/config.ini

clean:
	rm -rf build dist out artifacts
	find . -name '__pycache__' -type d -prune -exec rm -rf {} +
	find . -name '*.pyc' -delete

dist:
	./scripts/make-source-archive.sh $(VERSION)
