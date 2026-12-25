# Development helpers for hakuna-dots. Run `make help` to list them.
#
# Tools: qt6-declarative (qmllint, qmlformat), quickshell, shellcheck, shfmt, stylua, python.
# The git hook (.githooks/pre-commit) and CI (.github/workflows/lint.yml) run
# `make lint`, so all three check the same thing.

QT_BIN      ?= /usr/lib/qt6/bin
QMLFORMAT   := $(QT_BIN)/qmlformat
QS_DIR      := home/.config/quickshell
QML_FILES    = $(shell find $(QS_DIR) -name '*.qml' | sort)
SH_FILES     = $(shell grep -rlE '^.!.*\b(ba)?sh\b' home scripts .githooks install.sh | sort)
LUA_DIRS    := home/.config
MAX_LINES   ?= 400
MIN_LINES   ?= 8
SHFMT_FLAGS := -i 4 -ci -bn -sr

.DEFAULT_GOAL := help
.PHONY: help lint fmt lint-qml lint-sh lint-lua lint-length lint-reuse fmt-qml fmt-sh fmt-lua hooks

help: ## Show this list
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{ printf "  %-10s %s\n", $$1, $$2 }'

lint: lint-qml lint-sh lint-lua lint-length lint-reuse ## Check everything (formatting included), change nothing

fmt: fmt-qml fmt-sh fmt-lua ## Format every file in place

lint-qml:
	@echo ":: QML"
	@scripts/lint-qml.sh
	@status=0; for f in $(QML_FILES); do \
		$(QMLFORMAT) "$$f" | diff -q "$$f" - > /dev/null || { echo "not formatted: $$f"; status=1; }; \
	done; exit $$status

lint-sh:
	@echo ":: Shell"
	@shellcheck $(SH_FILES)
	@shfmt $(SHFMT_FLAGS) -d $(SH_FILES)

lint-lua:
	@echo ":: Lua"
	@stylua --check $(LUA_DIRS)

lint-length: ## Fail if a file has more than MAX_LINES lines
	@echo ":: Length"
	@MAX_LINES=$(MAX_LINES) scripts/lint-length.sh

lint-reuse: ## Fail if MIN_LINES lines are copied, or a colour is not from Theme
	@echo ":: Reuse"
	@MIN_LINES=$(MIN_LINES) scripts/lint-reuse.py

fmt-qml:
	@$(QMLFORMAT) -i $(QML_FILES)

fmt-sh:
	@shfmt $(SHFMT_FLAGS) -w $(SH_FILES)

fmt-lua:
	@stylua $(LUA_DIRS)

hooks: ## Run `make lint` before every commit (install.sh does this too)
	@git config core.hooksPath .githooks
	@echo "Git hooks enabled from .githooks/"
