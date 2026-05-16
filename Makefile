# Nuzzle LM — top-level Makefile
#
# Layout:
#   app/      — Tauri 2 desktop shell + Vue 3/Vite frontend (npm)
#   backend/  — FastAPI sidecar (uv-managed Python)
#
# Most targets fan out to per-subsystem variants (`-app`, `-backend`).
# Run `make help` for the full list.

SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

APP_DIR     := app
BACKEND_DIR := backend

BACKEND_HOST ?= 127.0.0.1
BACKEND_PORT ?= 8000

NPM := npm --prefix $(APP_DIR)
UV  := uv --project $(BACKEND_DIR)

# ---------------------------------------------------------------------------
# Help
# ---------------------------------------------------------------------------

.PHONY: help
help: ## Show available targets
	@awk 'BEGIN {FS = ":.*?## "; printf "Targets:\n"} \
	      /^[a-zA-Z0-9_.-]+:.*?## / {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}' \
	      $(MAKEFILE_LIST)

# ---------------------------------------------------------------------------
# Install
# ---------------------------------------------------------------------------

.PHONY: install install-app install-backend
install: install-app install-backend ## Install all dependencies

install-app: ## Install frontend (npm) dependencies
	$(NPM) install

install-backend: ## Sync backend Python dependencies via uv
	$(UV) sync

# ---------------------------------------------------------------------------
# Dev
# ---------------------------------------------------------------------------

.PHONY: dev dev-app dev-frontend dev-backend
dev: ## Run desktop app + backend together (parallel; Ctrl-C stops both)
	@$(MAKE) -j 2 --no-print-directory dev-backend dev-app

dev-app: ## Run the Tauri desktop shell in dev mode (Vite + Rust)
	$(NPM) run tauri:dev

dev-frontend: ## Run only the Vite dev server (browser preview, no Tauri)
	$(NPM) run dev

dev-backend: ## Run the FastAPI backend with autoreload
	$(UV) run uvicorn nuzzle.main:app \
		--reload \
		--host $(BACKEND_HOST) \
		--port $(BACKEND_PORT)

# ---------------------------------------------------------------------------
# Run (production-like)
# ---------------------------------------------------------------------------

.PHONY: run run-backend
run: build-app ## Run the production-built desktop bundle
	@bundle=$$(find $(APP_DIR)/src-tauri/target/release -maxdepth 1 -type f -executable \
	          -not -name '*.so' -not -name '*.d' -print -quit); \
	if [ -z "$$bundle" ]; then \
	  echo "No release binary found — run 'make build-app' first."; exit 1; \
	fi; \
	echo "Launching $$bundle"; "$$bundle"

run-backend: ## Run the backend without autoreload (production-like)
	$(UV) run uvicorn nuzzle.main:app \
		--host $(BACKEND_HOST) \
		--port $(BACKEND_PORT)

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------

.PHONY: build build-app build-frontend build-backend
build: build-frontend build-backend build-app ## Build everything

build-app: ## Build the Tauri desktop bundle (installers + binary)
	$(NPM) run tauri:build

build-frontend: ## Build the Vue/Vite assets only
	$(NPM) run build

build-backend: ## Build the backend wheel + sdist into backend/dist
	$(UV) build

# ---------------------------------------------------------------------------
# Test
# ---------------------------------------------------------------------------

.PHONY: test test-app test-backend
test: test-app test-backend ## Run all tests

test-app: ## Type-check the frontend (no unit test runner configured yet)
	$(NPM) run type-check

test-backend: ## Run backend tests with pytest
	$(UV) run pytest

# ---------------------------------------------------------------------------
# Lint & format
# ---------------------------------------------------------------------------

.PHONY: lint lint-app lint-backend format format-app format-backend typecheck
lint: lint-app lint-backend ## Lint everything

lint-app: ## Check frontend formatting + types
	$(NPM) exec -- prettier --check "src/**/*.{ts,vue,json,css,html}"
	$(NPM) run type-check

lint-backend: ## Run ruff lint on the backend
	$(UV) run ruff check .

format: format-app format-backend ## Format everything in place

format-app: ## Format frontend with Prettier
	$(NPM) exec -- prettier --write "src/**/*.{ts,vue,json,css,html}"

format-backend: ## Format backend with ruff (format + lint --fix)
	$(UV) run ruff format .
	$(UV) run ruff check --fix .

typecheck: ## vue-tsc type-check (alias for test-app)
	$(NPM) run type-check

# ---------------------------------------------------------------------------
# Manage / utilities
# ---------------------------------------------------------------------------

.PHONY: shell-backend tauri
shell-backend: ## Open a Python REPL with the backend importable
	$(UV) run python -i -c "from nuzzle.main import app; print('loaded: nuzzle.main:app')"

tauri: ## Pass-through to the tauri CLI: make tauri CMD="info"
	@if [ -z "$(CMD)" ]; then echo "Usage: make tauri CMD=\"<args>\""; exit 2; fi
	$(NPM) run tauri -- $(CMD)

# ---------------------------------------------------------------------------
# Clean
# ---------------------------------------------------------------------------

.PHONY: clean clean-deps
clean: ## Remove build artifacts (keeps node_modules and .venv)
	rm -rf $(APP_DIR)/dist
	rm -rf $(APP_DIR)/src-tauri/target
	rm -rf $(BACKEND_DIR)/dist
	find $(BACKEND_DIR) -type d -name __pycache__ -prune -exec rm -rf {} +
	find $(BACKEND_DIR) -type d -name .pytest_cache -prune -exec rm -rf {} +
	find $(BACKEND_DIR) -type d -name .ruff_cache -prune -exec rm -rf {} +

clean-deps: clean ## Also remove node_modules and the Python .venv
	rm -rf $(APP_DIR)/node_modules
	rm -rf $(BACKEND_DIR)/.venv
