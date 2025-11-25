# Makefile for dropshiping-system- (cursor-1 branch)
# Common development tasks: env sync, dev server, tests, AI checks, security audit.

# Default shell
SHELL := /bin/bash

# Directory for scripts
SCRIPTS_DIR := scripts

# Path to env sync script
SYNC_ENV_SCRIPT := $(SCRIPTS_DIR)/sync_env.sh

# Build scripts
BUILD_FAST_SCRIPT := $(SCRIPTS_DIR)/build-fast.sh
DOCKER_BUILD_FAST_SCRIPT := $(SCRIPTS_DIR)/docker-build-fast.sh
BUILD_METRICS_SCRIPT := $(SCRIPTS_DIR)/build-metrics.sh

# Deploy scripts
DEPLOY_PARALLEL_SCRIPT := $(SCRIPTS_DIR)/deploy_parallel.sh
DEPLOY_AGENTS_SCRIPT := $(SCRIPTS_DIR)/deploy_parallel_agents.sh

# Helper: choose package runner (pnpm > npm > yarn)
define run_js
if command -v pnpm >/dev/null 2>&1; then \
  pnpm $(1); \
elif command -v npm >/dev/null 2>&1; then \
  npm run $(1); \
elif command -v yarn >/dev/null 2>&1; then \
  yarn $(1); \
else \
  echo "No pnpm / npm / yarn found. Install one of them."; \
  exit 1; \
fi
endef

.PHONY: help
help:
	@echo "Available targets:"
	@echo ""
	@echo "🚀 Fast Build Commands:"
	@echo "  make build-fast              - Fast build with parallel execution and caching"
	@echo "  make build-cache            - Build with dependency caching"
	@echo "  make build-watch             - Incremental build with watch mode"
	@echo "  make build-prod-optimized   - Production build with all optimizations"
	@echo "  make docker-build-fast      - Fast Docker build with BuildKit"
	@echo "  make build-metrics          - Show build performance metrics"
	@echo ""
	@echo "💻 Development:"
	@echo "  make sync-env    - Generate .env from Bitwarden CLI"
	@echo "  make dev         - Start dev server"
	@echo "  make test        - Run tests"
	@echo "  make lint        - Run linter"
	@echo "  make audit       - Run dependency security audit"
	@echo "  make ai-check    - Run AI pipeline (lint + test + audit)"
	@echo "  make install     - Install JS deps"
	@echo "  make check-tools - Verify required tools (bw, jq, node, git, .gitignore)"
	@echo ""
	@echo "🚀 Deployment:"
	@echo "  make deploy-parallel - Parallel deployment of all components (Web, Supabase, n8n)"
	@echo "  make deploy-agents   - Parallel deployment with 4 agents (Frontend, Backend, DevOps, Docs)"

.PHONY: sync-env
sync-env:
	@if [ ! -x "$(SYNC_ENV_SCRIPT)" ]; then \
	  echo "Fixing permissions for $(SYNC_ENV_SCRIPT)..."; \
	  chmod +x $(SYNC_ENV_SCRIPT); \
	fi
	@if [ -z "$$BW_SESSION" ]; then \
	  echo "BW_SESSION is not set."; \
	  echo "Run: export BW_SESSION=$$(bw unlock --raw)"; \
	  exit 1; \
	fi
	@echo "Syncing .env from Bitwarden..."
	@$(SYNC_ENV_SCRIPT)

.PHONY: dev
dev:
	@echo "Starting dev server..."
	@$(call run_js,dev)

.PHONY: test
test:
	@echo "Running tests..."
	@$(call run_js,test)

.PHONY: lint
lint:
	@echo "Running linter..."
	@$(call run_js,lint)

.PHONY: install
install:
	@echo "Installing JS dependencies..."
	@if command -v pnpm >/dev/null 2>&1; then \
	  pnpm install; \
	elif command -v npm >/dev/null 2>&1; then \
	  npm install; \
	elif command -v yarn >/dev/null 2>&1; then \
	  yarn install; \
	else \
	  echo "No pnpm / npm / yarn found. Install one of them."; \
	  exit 1; \
	fi

.PHONY: audit
audit:
	@echo "Running security audit..."
	@if command -v pnpm >/dev/null 2>&1; then \
	  pnpm audit --prod || true; \
	elif command -v npm >/dev/null 2>&1; then \
	  npm audit --production || true; \
	else \
	  echo "Skipping audit (no node package manager found)"; \
	fi
	@echo "✅ Security audit completed (check output above for any issues)."

.PHONY: ai-check
ai-check:
	@echo "Running AI check pipeline..."
	@$(MAKE) lint
	@$(MAKE) test
	@$(MAKE) audit
	@echo "🚀 AI Pipeline: lint + test + audit done."

.PHONY: check-tools
check-tools:
	@echo "Checking development tools..."
	@command -v git >/dev/null && echo "✅ git found" || echo "❌ git missing"
	@command -v node >/dev/null && echo "✅ node found" || echo "❌ node missing"
	@command -v bw >/dev/null && echo "✅ bw (Bitwarden) found" || echo "❌ bw missing"
	@command -v jq >/dev/null && echo "✅ jq found" || echo "❌ jq missing"
	@if [ -f .gitignore ]; then echo "✅ .gitignore exists"; else echo "❌ .gitignore MISSING (Security Risk)"; fi

# ============================================================
# 🚀 FAST BUILD COMMANDS
# ============================================================

.PHONY: build-fast
build-fast:
	@echo "🚀 Fast build with parallel execution..."
	@if [ ! -x "$(BUILD_FAST_SCRIPT)" ]; then \
	  echo "Fixing permissions for $(BUILD_FAST_SCRIPT)..."; \
	  chmod +x $(BUILD_FAST_SCRIPT); \
	fi
	@$(BUILD_METRICS_SCRIPT) start "fast-build"
	@$(BUILD_FAST_SCRIPT) || ($(BUILD_METRICS_SCRIPT) end "fast-build" && exit 1)
	@$(BUILD_METRICS_SCRIPT) end "fast-build"

.PHONY: build-cache
build-cache:
	@echo "📦 Building with dependency caching..."
	@cd web && \
	if command -v pnpm >/dev/null 2>&1; then \
	  pnpm install --frozen-lockfile && pnpm run build; \
	elif command -v npm >/dev/null 2>&1; then \
	  npm ci && npm run build; \
	elif command -v yarn >/dev/null 2>&1; then \
	  yarn install --frozen-lockfile && yarn build; \
	fi

.PHONY: build-watch
build-watch:
	@echo "👀 Starting incremental build with watch mode..."
	@cd web && \
	if command -v pnpm >/dev/null 2>&1; then \
	  pnpm run dev; \
	elif command -v npm >/dev/null 2>&1; then \
	  npm run dev; \
	elif command -v yarn >/dev/null 2>&1; then \
	  yarn dev; \
	fi

.PHONY: build-prod-optimized
build-prod-optimized:
	@echo "⚡ Production build with all optimizations..."
	@$(BUILD_METRICS_SCRIPT) start "prod-optimized"
	@cd web && \
	export NODE_ENV=production && \
	export NEXT_TELEMETRY_DISABLED=1 && \
	if command -v pnpm >/dev/null 2>&1; then \
	  pnpm install --frozen-lockfile && pnpm run build; \
	elif command -v npm >/dev/null 2>&1; then \
	  npm ci && npm run build; \
	elif command -v yarn >/dev/null 2>&1; then \
	  yarn install --frozen-lockfile && yarn build; \
	fi
	@$(BUILD_METRICS_SCRIPT) end "prod-optimized"
	@echo "✅ Optimized production build completed!"

.PHONY: docker-build-fast
docker-build-fast:
	@echo "🐳 Fast Docker build with BuildKit..."
	@if [ ! -x "$(DOCKER_BUILD_FAST_SCRIPT)" ]; then \
	  echo "Fixing permissions for $(DOCKER_BUILD_FAST_SCRIPT)..."; \
	  chmod +x $(DOCKER_BUILD_FAST_SCRIPT); \
	fi
	@$(BUILD_METRICS_SCRIPT) start "docker-build"
	@$(DOCKER_BUILD_FAST_SCRIPT) || ($(BUILD_METRICS_SCRIPT) end "docker-build" && exit 1)
	@$(BUILD_METRICS_SCRIPT) end "docker-build"

.PHONY: build-metrics
build-metrics:
	@if [ ! -x "$(BUILD_METRICS_SCRIPT)" ]; then \
	  echo "Fixing permissions for $(BUILD_METRICS_SCRIPT)..."; \
	  chmod +x $(BUILD_METRICS_SCRIPT); \
	fi
	@$(BUILD_METRICS_SCRIPT) stats

# ============================================================
# 🚀 DEPLOYMENT COMMANDS
# ============================================================

.PHONY: deploy-parallel
deploy-parallel:
	@echo "🚀 Parallel deployment of all components..."
	@if [ ! -x "$(DEPLOY_PARALLEL_SCRIPT)" ]; then \
	  echo "Fixing permissions for $(DEPLOY_PARALLEL_SCRIPT)..."; \
	  chmod +x $(DEPLOY_PARALLEL_SCRIPT); \
	fi
	@$(DEPLOY_PARALLEL_SCRIPT)

.PHONY: deploy-agents
deploy-agents:
	@echo "🤖 Parallel deployment with 4 agents..."
	@if [ ! -x "$(DEPLOY_AGENTS_SCRIPT)" ]; then \
	  echo "Fixing permissions for $(DEPLOY_AGENTS_SCRIPT)..."; \
	  chmod +x $(DEPLOY_AGENTS_SCRIPT); \
	fi
	@$(DEPLOY_AGENTS_SCRIPT)

.PHONY: link-supabase
link-supabase:
	@echo "🔗 Linking Supabase project..."
	@if [ ! -x "$(SCRIPTS_DIR)/link_supabase.sh" ]; then \
	  echo "Fixing permissions for $(SCRIPTS_DIR)/link_supabase.sh..."; \
	  chmod +x $(SCRIPTS_DIR)/link_supabase.sh; \
	fi
	@$(SCRIPTS_DIR)/link_supabase.sh

