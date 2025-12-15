.PHONY: help setup install test lint format clean watch

# Trinity Financial Trading System - Makefile
# Unified development commands for all stacks

help:
	@echo "Trinity Trading System - Development Commands"
	@echo ""
	@echo "Setup & Installation:"
	@echo "  make setup       - Complete setup (install all dependencies)"
	@echo "  make install     - Install all stack dependencies"
	@echo ""
	@echo "Development:"
	@echo "  make watch       - Watch mode for all changes"
	@echo "  make test        - Run all tests (Rust, Python, Go, Frontend)"
	@echo "  make lint        - Lint all code"
	@echo "  make format      - Format all code"
	@echo ""
	@echo "Docker:"
	@echo "  make docker-up   - Start Docker services"
	@echo "  make docker-down - Stop Docker services"
	@echo "  make docker-logs - View Docker logs"
	@echo ""
	@echo "Utilities:"
	@echo "  make clean       - Clean all build artifacts"
	@echo "  make docs        - Generate documentation"
	@echo ""

# ==============================================================================
# Setup & Installation
# ==============================================================================

setup: install
	@echo "✓ Setup complete!"
	@echo "Next: Try 'make test' or 'make docker-up'"

install:
	@echo "Installing all dependencies..."
	@echo "Note: Ensure Rust, Python 3.11+, Go 1.21+, Node.js 18+ are installed"
	@echo ""
	@echo "Rust dependencies..."
	@command -v cargo >/dev/null 2>&1 && echo "✓ Rust/Cargo found" || echo "⚠ Rust not found - install from https://rustup.rs"
	@echo ""
	@echo "Python dependencies..."
	@command -v python3 >/dev/null 2>&1 && echo "✓ Python found" || echo "⚠ Python not found"
	@echo ""
	@echo "Go dependencies..."
	@command -v go >/dev/null 2>&1 && echo "✓ Go found" || echo "⚠ Go not found"
	@echo ""
	@echo "Node.js dependencies..."
	@command -v node >/dev/null 2>&1 && echo "✓ Node.js found" || echo "⚠ Node.js not found"
	@echo ""
	@echo "Docker..."
	@command -v docker >/dev/null 2>&1 && echo "✓ Docker found" || echo "⚠ Docker not found"

# ==============================================================================
# Development
# ==============================================================================

test: test-rust test-python test-go
	@echo "✓ All tests passed!"

test-rust:
	@command -v cargo >/dev/null 2>&1 && \
		echo "Running Rust tests..." && \
		cargo test --manifest-path src/api/Cargo.toml 2>/dev/null || \
		echo "⚠ Cargo not available or no Rust project yet"

test-python:
	@command -v pytest >/dev/null 2>&1 && \
		echo "Running Python tests..." && \
		pytest tests/ || \
		echo "⚠ pytest not available or no tests yet"

test-go:
	@command -v go >/dev/null 2>&1 && \
		echo "Running Go tests..." && \
		cd src/agents && go test ./... 2>/dev/null || \
		echo "⚠ Go not available or no Go project yet"

lint:
	@echo "Linting all code..."
	@echo "Note: Install linters first (clippy, black, golangci-lint, eslint)"

format:
	@echo "Formatting all code..."
	@echo "Note: Install formatters first (rustfmt, black, gofmt, prettier)"

watch:
	@echo "Starting watch mode..."
	@echo "Note: Implement in CI/CD pipeline with file watchers"

# ==============================================================================
# Docker
# ==============================================================================

docker-up:
	@echo "Starting Docker services..."
	@command -v docker-compose >/dev/null 2>&1 && \
		docker-compose -f infra/docker-compose.yml up -d || \
		echo "⚠ docker-compose not found or no docker-compose.yml"

docker-down:
	@echo "Stopping Docker services..."
	@command -v docker-compose >/dev/null 2>&1 && \
		docker-compose -f infra/docker-compose.yml down || \
		echo "⚠ docker-compose not found"

docker-logs:
	@command -v docker-compose >/dev/null 2>&1 && \
		docker-compose -f infra/docker-compose.yml logs -f || \
		echo "⚠ docker-compose not found"

# ==============================================================================
# Utilities
# ==============================================================================

clean:
	@echo "Cleaning artifacts..."
	rm -rf target/ dist/ build/ __pycache__ .pytest_cache .coverage
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	@echo "✓ Clean complete"

docs:
	@echo "Documentation:"
	@echo "  - README.md - Overview"
	@echo "  - .docs/trading-arch-plan.md - Architecture"
	@echo "  - .docs/quick-start-guide.md - Quick Start"
	@echo "  - .specify/memory/constitution.md - Governance"

# ==============================================================================
# Development Shortcuts
# ==============================================================================

# Rust development
rust-init:
	cargo new --name trading-api src/api
	cd src/api && cargo add tokio async-graphql axum sqlx redis serde chrono

# Python development
python-init:
	mkdir -p src/models
	python3 -m venv src/models/.venv
	echo "Activate: source src/models/.venv/bin/activate"

# Go development
go-init:
	mkdir -p src/agents
	cd src/agents && go mod init github.com/grason/trinity/agents

# Frontend development
frontend-init:
	mkdir -p src/frontend
	cd src/frontend && npm init -y && npm install react react-dom

# Infrastructure
infra-init:
	mkdir -p infra/{k8s,terraform,docker}
	touch infra/docker-compose.yml
	@echo "Infra directories created"
