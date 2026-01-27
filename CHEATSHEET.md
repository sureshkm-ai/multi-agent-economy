# Quick Reference - Conda + Poetry Hybrid Workflow

## 🚀 Initial Setup (One-time)

```bash
# 1. Create conda environment
conda env create -f environment.yml

# 2. Activate environment
conda activate multi-agent-economy

# 3. Install Python dependencies
poetry install --extras gcp --with dev --no-root

# 4. Generate synthetic data
make generate-data

# 5. Verify installation
make verify
```

---

## 📅 Daily Workflow

```bash
# Start your day
conda activate multi-agent-economy

# Your workflow here...
# (run simulations, tests, etc.)

# End of day
conda deactivate
```

---

## 📦 Adding Dependencies

### Scientific Package (via Conda)
```bash
# 1. Edit environment.yml
# Add:   - new-package>=1.0.0

# 2. Update environment
conda env update -f environment.yml --prune
```

### Python Package (via Poetry)
```bash
# Add package
poetry add package-name

# Add with specific version
poetry add "package-name>=1.0.0"

# Add dev dependency
poetry add --group dev package-name
```

---

## 🎯 Common Commands

| Task | Command |
|------|---------|
| **Activate environment** | `conda activate multi-agent-economy` |
| **Deactivate** | `conda deactivate` |
| **Install deps** | `make install-dev` |
| **Run simulation** | `make run-sim` |
| **Run tests** | `make test` |
| **Format code** | `make format` |
| **Lint code** | `make lint` |
| **Run app** | `make run-app` |
| **Generate data** | `make generate-data` |
| **Clean caches** | `make clean` |
| **Check environment** | `make info` |

---

## 🧪 Testing

```bash
# All tests with coverage
make test

# Unit tests only
make test-unit

# Fast tests (skip slow)
make test-fast

# Coverage report
make test-coverage
open htmlcov/index.html
```

---

## 🔧 Code Quality

```bash
# Format code (black + isort)
make format

# Lint (ruff)
make lint

# Type check (mypy)
make typecheck

# Run all quality checks
make quality
```

---

## 🐛 Troubleshooting

### Poetry creating virtualenv?
```bash
# Verify poetry.toml
cat poetry.toml
# Should show: create = false

# If wrong, fix it:
echo -e "[virtualenvs]\ncreate = false" > poetry.toml
poetry install --no-root
```

### Wrong Python version?
```bash
# Check active environment
conda info --envs

# Should show: * multi-agent-economy

# If not, activate:
conda activate multi-agent-economy
```

### Jupyter kernel missing?
```bash
# Install kernel
make jupyter-kernel

# Restart Jupyter and select kernel
```

### Import errors?
```bash
# Verify installation
make verify

# Reinstall if needed
make install-dev
```

---

## 📊 Environment Info

```bash
# Show environment details
make info

# List conda packages
conda list

# List poetry packages
poetry show

# Check which Python
which python

# Check which pip
which pip
```

---

## 🗑️ Cleanup

```bash
# Clean temp files
make clean

# Clean generated data (careful!)
make clean-data

# Full reset
make reset
```

---

## 🔄 Updates

```bash
# Update conda packages
conda update --all

# Update poetry packages
poetry update

# Export updated environment
make env-export
```

---

## 🎓 Key Principles

1. **Always activate conda first**: `conda activate multi-agent-economy`
2. **Conda for scientific packages**: numpy, scipy, pandas, matplotlib
3. **Poetry for pure Python**: langchain, anthropic, streamlit
4. **poetry.toml prevents virtualenv creation**: Ensures poetry uses conda env
5. **Commit poetry.lock**: Guarantees reproducibility

---

## 📁 Important Files

| File | Purpose |
|------|---------|
| `environment.yml` | Conda environment specification |
| `poetry.toml` | Poetry config (no virtualenv) |
| `pyproject.toml` | Python dependencies (poetry) |
| `poetry.lock` | Locked dependency versions |
| `.env` | Environment variables (API keys) |
| `Makefile` | Convenient command shortcuts |

---

## 🆘 Getting Help

```bash
# Show all Makefile commands
make help

# Check setup guide
cat SETUP.md

# Verify environment
make verify
```

---

## ⚡ Quick Commands Reference

```bash
# Setup
make env-create          # Create conda env
make install-dev         # Install deps
make generate-data       # Generate synthetic data

# Development
make run-sim            # Run simulation
make run-app            # Streamlit dashboard
make test               # Run tests
make format             # Format code

# Maintenance
make update             # Update deps
make clean              # Clean caches
make verify             # Verify setup
```

---

**Pro Tip**: Add this to your `~/.bashrc` or `~/.zshrc`:
```bash
alias mae='conda activate multi-agent-economy'
alias mrun='make run-sim'
alias mtest='make test'
alias mapp='make run-app'
```

Then you can use:
- `mae` to activate environment
- `mrun` to run simulation
- `mtest` to run tests
- `mapp` to start app

---

*Keep this cheatsheet handy while developing!* 📌
