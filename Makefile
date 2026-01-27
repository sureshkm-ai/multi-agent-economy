.PHONY: help install install-dev update clean test lint format run-sim run-app docker-build docker-up docker-down

# Default target
.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

##@ Help

help: ## Display this help message
	@echo "$(BLUE)Multi-Agent Economy Simulation - Makefile Commands$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"; printf "Usage:\n  make $(GREEN)<target>$(NC)\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2 } /^##@/ { printf "\n$(BLUE)%s$(NC)\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Environment Setup

env-create: ## Create conda environment from environment.yml
	@echo "$(BLUE)Creating conda environment...$(NC)"
	conda env create -f environment.yml
	@echo "$(GREEN)✓ Conda environment 'multi-agent-economy' created$(NC)"
	@echo "$(YELLOW)Next: Run 'conda activate multi-agent-economy' then 'make install'$(NC)"

env-update: ## Update conda environment from environment.yml
	@echo "$(BLUE)Updating conda environment...$(NC)"
	conda env update -f environment.yml --prune
	@echo "$(GREEN)✓ Environment updated$(NC)"

env-export: ## Export current conda environment to environment.yml
	@echo "$(BLUE)Exporting conda environment...$(NC)"
	conda env export --no-builds > environment.yml
	@echo "$(GREEN)✓ Environment exported to environment.yml$(NC)"

env-remove: ## Remove conda environment
	@echo "$(RED)Removing conda environment 'multi-agent-economy'...$(NC)"
	conda env remove -n multi-agent-economy
	@echo "$(GREEN)✓ Environment removed$(NC)"

##@ Dependency Management

install: ## Install poetry dependencies (basic)
	@echo "$(BLUE)Installing dependencies via Poetry...$(NC)"
	poetry install --no-root
	@echo "$(GREEN)✓ Dependencies installed$(NC)"

install-gcp: ## Install with GCP extras
	@echo "$(BLUE)Installing dependencies with GCP extras...$(NC)"
	poetry install --extras gcp --no-root
	@echo "$(GREEN)✓ Dependencies installed with GCP support$(NC)"

install-dev: ## Install with dev dependencies (recommended for development)
	@echo "$(BLUE)Installing dependencies with dev tools...$(NC)"
	poetry install --extras gcp --with dev --no-root
	@echo "$(GREEN)✓ Development environment ready$(NC)"

install-all: ## Install all dependencies with all extras
	@echo "$(BLUE)Installing all dependencies...$(NC)"
	poetry install --extras all --with dev --no-root
	@echo "$(GREEN)✓ All dependencies installed$(NC)"

update: ## Update all poetry dependencies
	@echo "$(BLUE)Updating dependencies...$(NC)"
	poetry update
	@echo "$(GREEN)✓ Dependencies updated$(NC)"

lock: ## Generate poetry.lock file without installing
	@echo "$(BLUE)Generating lock file...$(NC)"
	poetry lock
	@echo "$(GREEN)✓ Lock file generated$(NC)"

##@ Data Generation

generate-data: ## Generate synthetic data (personas, market history)
	@echo "$(BLUE)Generating synthetic data...$(NC)"
	python scripts/generate_synthetic_data.py --agents 100 --history-days 30
	@echo "$(GREEN)✓ Synthetic data generated$(NC)"

##@ Simulation

run-sim: ## Run 30-day simulation (interactive mode)
	@echo "$(BLUE)Running simulation...$(NC)"
	python scripts/run_simulation.py --days 30 --mode interactive

run-sim-batch: ## Run simulation in batch mode (faster)
	@echo "$(BLUE)Running simulation in batch mode...$(NC)"
	python scripts/run_simulation.py --days 30 --mode batch

run-sim-long: ## Run 100-day simulation
	@echo "$(BLUE)Running 100-day simulation...$(NC)"
	python scripts/run_simulation.py --days 100 --mode batch

run-experiments: ## Run ablation experiments
	@echo "$(BLUE)Running experiments...$(NC)"
	python scripts/run_experiments.py --config configs/experiments/baseline.yaml

##@ Application

run-app: ## Run Streamlit dashboard
	@echo "$(BLUE)Starting Streamlit app...$(NC)"
	streamlit run app/main.py

run-api: ## Run FastAPI server (if using API extra)
	@echo "$(BLUE)Starting API server...$(NC)"
	uvicorn app.api:app --reload --host 0.0.0.0 --port 8000

##@ Testing

test: ## Run all tests with coverage
	@echo "$(BLUE)Running tests...$(NC)"
	pytest tests/ -v --cov=src --cov-report=term-missing --cov-report=html

test-unit: ## Run unit tests only
	@echo "$(BLUE)Running unit tests...$(NC)"
	pytest tests/unit/ -v

test-integration: ## Run integration tests
	@echo "$(BLUE)Running integration tests...$(NC)"
	pytest tests/integration/ -v

test-e2e: ## Run end-to-end tests
	@echo "$(BLUE)Running E2E tests...$(NC)"
	pytest tests/e2e/ -v

test-fast: ## Run tests without slow tests
	@echo "$(BLUE)Running fast tests...$(NC)"
	pytest tests/ -v -m "not slow"

test-coverage: ## Generate HTML coverage report
	@echo "$(BLUE)Generating coverage report...$(NC)"
	pytest tests/ --cov=src --cov-report=html
	@echo "$(GREEN)✓ Coverage report: htmlcov/index.html$(NC)"

##@ Code Quality

format: ## Format code with black and isort
	@echo "$(BLUE)Formatting code...$(NC)"
	poetry run black src/ tests/ scripts/ app/
	poetry run isort src/ tests/ scripts/ app/
	@echo "$(GREEN)✓ Code formatted$(NC)"

lint: ## Lint code with ruff
	@echo "$(BLUE)Linting code...$(NC)"
	poetry run ruff check src/ tests/ scripts/ app/
	@echo "$(GREEN)✓ Linting complete$(NC)"

lint-fix: ## Lint and auto-fix issues
	@echo "$(BLUE)Linting with auto-fix...$(NC)"
	poetry run ruff check --fix src/ tests/ scripts/ app/

typecheck: ## Type check with mypy
	@echo "$(BLUE)Type checking...$(NC)"
	poetry run mypy src/
	@echo "$(GREEN)✓ Type checking complete$(NC)"

security: ## Run security checks with bandit
	@echo "$(BLUE)Running security checks...$(NC)"
	poetry run bandit -r src/
	@echo "$(GREEN)✓ Security scan complete$(NC)"

security-audit: ## Run pip-audit for dependency vulnerabilities
	@echo "$(BLUE)Running dependency security audit...$(NC)"
	pip install pip-audit
	pip-audit
	@echo "$(GREEN)✓ Dependency audit complete$(NC)"

security-update: ## Update dependencies to fix security vulnerabilities
	@echo "$(BLUE)Running security update...$(NC)"
	chmod +x update_security.sh
	./update_security.sh

security-all: security security-audit ## Run all security checks
	@echo "$(GREEN)✓ All security checks passed$(NC)"

quality: format lint typecheck ## Run all code quality checks
	@echo "$(GREEN)✓ All quality checks passed$(NC)"

##@ Documentation

docs-serve: ## Serve documentation locally
	@echo "$(BLUE)Serving documentation...$(NC)"
	poetry run mkdocs serve

docs-build: ## Build documentation
	@echo "$(BLUE)Building documentation...$(NC)"
	poetry run mkdocs build
	@echo "$(GREEN)✓ Documentation built to site/$(NC)"

##@ Docker

docker-build: ## Build Docker image
	@echo "$(BLUE)Building Docker image...$(NC)"
	docker build -t multi-agent-economy:latest .
	@echo "$(GREEN)✓ Docker image built$(NC)"

docker-up: ## Start Docker containers
	@echo "$(BLUE)Starting Docker containers...$(NC)"
	docker-compose up -d
	@echo "$(GREEN)✓ Containers started$(NC)"
	@echo "$(YELLOW)Check logs: docker-compose logs -f$(NC)"

docker-down: ## Stop Docker containers
	@echo "$(BLUE)Stopping Docker containers...$(NC)"
	docker-compose down
	@echo "$(GREEN)✓ Containers stopped$(NC)"

docker-logs: ## View Docker logs
	docker-compose logs -f

docker-clean: ## Remove Docker containers and volumes
	@echo "$(RED)Cleaning Docker containers and volumes...$(NC)"
	docker-compose down -v
	@echo "$(GREEN)✓ Docker cleaned$(NC)"

##@ Cleanup

clean: ## Clean temporary files and caches
	@echo "$(BLUE)Cleaning temporary files...$(NC)"
	find . -type f -name '*.pyc' -delete
	find . -type d -name '__pycache__' -delete
	find . -type d -name '*.egg-info' -exec rm -rf {} +
	find . -type d -name '.pytest_cache' -exec rm -rf {} +
	find . -type d -name '.mypy_cache' -exec rm -rf {} +
	find . -type d -name '.ruff_cache' -exec rm -rf {} +
	rm -rf htmlcov/ .coverage dist/ build/
	@echo "$(GREEN)✓ Cleaned$(NC)"

clean-data: ## Clean generated data (WARNING: Deletes synthetic data and outputs)
	@echo "$(RED)Cleaning generated data...$(NC)"
	rm -rf data/synthetic/*
	rm -rf data/outputs/*
	rm -rf data/checkpoints/*
	@echo "$(GREEN)✓ Data cleaned$(NC)"

reset: clean clean-data ## Full reset (clean + remove data)
	@echo "$(YELLOW)Full reset complete$(NC)"

##@ Jupyter

jupyter: ## Start JupyterLab
	@echo "$(BLUE)Starting JupyterLab...$(NC)"
	jupyter lab

jupyter-kernel: ## Install Jupyter kernel for this environment
	@echo "$(BLUE)Installing Jupyter kernel...$(NC)"
	python -m ipykernel install --user --name=multi-agent-economy --display-name="Multi-Agent Economy"
	@echo "$(GREEN)✓ Kernel installed$(NC)"

##@ Quick Start

setup: env-create ## Complete setup (create env, install deps, generate data)
	@echo "$(YELLOW)Please run: conda activate multi-agent-economy$(NC)"
	@echo "$(YELLOW)Then run: make setup-finish$(NC)"

setup-finish: install-dev generate-data ## Finish setup (run after activating conda env)
	@echo "$(GREEN)✓ Setup complete!$(NC)"
	@echo "$(YELLOW)Next steps:$(NC)"
	@echo "  1. Review configs: configs/"
	@echo "  2. Run simulation: make run-sim"
	@echo "  3. Start dashboard: make run-app"
	@echo "  4. Run tests: make test"

demo: generate-data run-sim ## Quick demo (generate data + run simulation)
	@echo "$(GREEN)✓ Demo complete$(NC)"

##@ Utilities

check-env: ## Check if conda environment is activated
	@if [ -z "$$CONDA_DEFAULT_ENV" ]; then \
		echo "$(RED)✗ No conda environment activated$(NC)"; \
		echo "$(YELLOW)Run: conda activate multi-agent-economy$(NC)"; \
		exit 1; \
	elif [ "$$CONDA_DEFAULT_ENV" != "multi-agent-economy" ]; then \
		echo "$(RED)✗ Wrong conda environment: $$CONDA_DEFAULT_ENV$(NC)"; \
		echo "$(YELLOW)Run: conda activate multi-agent-economy$(NC)"; \
		exit 1; \
	else \
		echo "$(GREEN)✓ Correct environment activated: $$CONDA_DEFAULT_ENV$(NC)"; \
	fi

info: check-env ## Show environment information
	@echo "$(BLUE)Environment Information:$(NC)"
	@echo "Python version: $$(python --version)"
	@echo "Conda environment: $$CONDA_DEFAULT_ENV"
	@echo "Poetry version: $$(poetry --version)"
	@echo "Installed packages (poetry): $$(poetry show | wc -l)"
	@echo "Installed packages (conda): $$(conda list | wc -l)"

verify: check-env ## Verify installation
	@echo "$(BLUE)Verifying installation...$(NC)"
	@python -c "import numpy; import pandas; import langchain; import mesa; print('$(GREEN)✓ All core imports successful$(NC)')" || echo "$(RED)✗ Import failed$(NC)"
	@echo "$(BLUE)Checking directory structure...$(NC)"
	@test -d src && echo "$(GREEN)✓ src/ exists$(NC)" || echo "$(RED)✗ src/ missing$(NC)"
	@test -d tests && echo "$(GREEN)✓ tests/ exists$(NC)" || echo "$(RED)✗ tests/ missing$(NC)"
	@test -d data && echo "$(GREEN)✓ data/ exists$(NC)" || echo "$(RED)✗ data/ missing$(NC)"
	@test -f pyproject.toml && echo "$(GREEN)✓ pyproject.toml exists$(NC)" || echo "$(RED)✗ pyproject.toml missing$(NC)"
	@test -f poetry.toml && echo "$(GREEN)✓ poetry.toml exists$(NC)" || echo "$(RED)✗ poetry.toml missing$(NC)"
	@echo "$(GREEN)✓ Verification complete$(NC)"

##@ CI/CD

ci-install: ## Install dependencies (for CI)
	poetry install --no-interaction --no-ansi --extras gcp --with dev --no-root

ci-test: ## Run tests (for CI)
	poetry run pytest tests/ --cov=src --cov-report=xml --cov-report=term

ci-lint: ## Run linting (for CI)
	poetry run ruff check src/ tests/
	poetry run black --check src/ tests/
	poetry run mypy src/

ci: ci-install ci-lint ci-test ## Run full CI pipeline locally
	@echo "$(GREEN)✓ CI pipeline complete$(NC)"
