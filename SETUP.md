# Setup Guide - Hybrid Conda + Poetry Approach

This project uses a **hybrid approach** for dependency management:
- **Conda** manages the Python environment and core scientific packages (numpy, scipy, pandas, etc.)
- **Poetry** manages pure Python dependencies and application libraries

This approach gives you:
- ✅ Optimized binaries for scientific computing (via Conda)
- ✅ Modern dependency management and lockfiles (via Poetry)
- ✅ Reproducible environments across machines
- ✅ Best practices for data science/ML projects

---

## 📋 Prerequisites

### Required Software

1. **Miniconda or Anaconda**
   - Download: https://docs.conda.io/en/latest/miniconda.html
   - Recommended: Miniconda (lighter weight)

2. **Poetry** (installed via pipx - recommended)
   ```bash
   # Install pipx first (if not already installed)
   python -m pip install --user pipx
   python -m pipx ensurepath
   
   # Install Poetry via pipx (isolated from conda)
   pipx install poetry
   
   # Verify installation
   poetry --version
   ```

   **Alternative:** Install Poetry inside conda environment (see Step 3 below)

3. **Git** (for version control)
   ```bash
   git --version
   ```

---

## 🚀 Quick Start (Recommended Workflow)

### Step 1: Clone the Repository

```bash
git clone https://github.com/sureshkm-ai/multi-agent-economy.git
cd multi-agent-economy
```

### Step 2: Create Conda Environment

```bash
# Create conda environment from environment.yml
conda env create -f environment.yml

# This installs:
# - Python 3.11
# - numpy, scipy, pandas, scikit-learn (optimized builds)
# - matplotlib, seaborn
# - Jupyter, JupyterLab, ipykernel
# - Poetry (inside the conda env)
```

**Expected output:**
```
Collecting package metadata (repodata.json): done
Solving environment: done
...
environment location: /path/to/miniconda3/envs/multi-agent-economy
```

### Step 3: Activate Conda Environment

```bash
conda activate multi-agent-economy

# Verify Python version
python --version  # Should show Python 3.11.x

# Verify conda packages installed
conda list | grep numpy
conda list | grep pandas
```

### Step 4: Configure Poetry (Critical!)

```bash
# Verify poetry.toml is present (should already be in repo)
cat poetry.toml

# Should contain:
# [virtualenvs]
# create = false
# in-project = false

# This tells Poetry to use the active conda environment
# instead of creating its own virtual environment
```

**If poetry.toml is missing, create it:**
```bash
cat > poetry.toml << EOF
[virtualenvs]
create = false
in-project = false
EOF
```

### Step 5: Install Python Dependencies via Poetry

```bash
# Basic installation (Phase 1)
poetry install --no-root

# With GCP extras (recommended)
poetry install --extras gcp --no-root

# With dev dependencies (for development)
poetry install --extras gcp --with dev --no-root

# Verify installation
poetry show  # Lists all installed packages
```

**Note:** `--no-root` flag prevents Poetry from installing the project itself in editable mode. You can omit it if you want editable installation.

### Step 6: Verify Installation

```bash
# Test imports
python -c "import numpy; import langchain; import mesa; print('✅ All imports successful!')"

# Check which environment pip is using
which pip  # Should point to conda environment

# Check installed packages
pip list | grep langchain
pip list | grep anthropic
```

---

## 📦 Understanding the Hybrid Setup

### What's Installed Where?

| Package Type | Installed Via | Why? |
|--------------|---------------|------|
| **Python** | Conda | Environment management |
| **numpy, scipy, pandas** | Conda | Optimized binaries (BLAS/LAPACK) |
| **matplotlib, seaborn** | Conda | Better compatibility with conda |
| **Jupyter, ipykernel** | Conda | Notebook support |
| **LangChain, LangGraph** | Poetry | Pure Python, frequent updates |
| **Anthropic, OpenAI** | Poetry | API clients, frequent updates |
| **Mesa, Streamlit** | Poetry | Application-specific libraries |
| **All other deps** | Poetry | Modern dependency management |

### File Structure

```
multi-agent-economy/
├── environment.yml          # Conda environment spec
├── poetry.toml              # Poetry config (no venv creation)
├── pyproject.toml           # Poetry dependencies
├── poetry.lock              # Locked dependency versions (auto-generated)
└── .env.example             # Environment variables template
```

---

## 🔄 Daily Workflow

### Activating the Environment

```bash
# Always activate conda environment first
conda activate multi-agent-economy

# Poetry will automatically use this environment
# No need to activate a separate virtualenv
```

### Adding New Dependencies

#### For Scientific/ML Packages (Add to Conda)

```bash
# Edit environment.yml, then update environment
conda env update -f environment.yml --prune

# Example: Adding a new conda package
# Edit environment.yml:
#   - new-package>=1.0.0
# Then run:
conda env update -f environment.yml --prune
```

#### For Pure Python Packages (Add via Poetry)

```bash
# Add new dependency
poetry add package-name

# Add dev dependency
poetry add --group dev package-name

# Add with extras
poetry add "package-name[extra]"

# This automatically updates pyproject.toml and poetry.lock
```

### Removing Dependencies

```bash
# Remove via poetry
poetry remove package-name

# For conda packages, edit environment.yml and run:
conda env update -f environment.yml --prune
```

---

## 🧪 Running Tests

```bash
# Activate environment
conda activate multi-agent-economy

# Run all tests
pytest tests/

# Run with coverage
pytest tests/ --cov=src --cov-report=html

# Run specific test file
pytest tests/unit/test_agents.py

# Run in parallel
pytest tests/ -n auto
```

---

## 🐳 Docker Integration (Optional)

If using Docker, the Dockerfile should:
1. Start from a conda base image
2. Copy environment.yml and create conda environment
3. Install poetry and dependencies

**Example Dockerfile snippet:**
```dockerfile
FROM continuumio/miniconda3:latest

# Copy environment files
COPY environment.yml poetry.toml pyproject.toml poetry.lock ./

# Create conda environment
RUN conda env create -f environment.yml

# Activate conda environment and install poetry deps
SHELL ["conda", "run", "-n", "multi-agent-economy", "/bin/bash", "-c"]
RUN pip install poetry && poetry install --no-root --extras gcp
```

---

## 🔧 Troubleshooting

### Issue: Poetry creates its own virtualenv

**Solution:**
```bash
# Verify poetry.toml exists and contains:
cat poetry.toml
# Should show:
# [virtualenvs]
# create = false

# If missing, create it
echo -e "[virtualenvs]\ncreate = false\nin-project = false" > poetry.toml

# Remove any existing poetry venvs
poetry env remove --all

# Reinstall
poetry install --no-root
```

### Issue: Package conflicts between conda and poetry

**Solution:**
```bash
# Uninstall the conflicting package from pip
pip uninstall package-name

# Reinstall from conda if it's a scientific package
conda install package-name

# Or remove from conda and use poetry version
conda remove package-name
poetry add package-name
```

### Issue: "ModuleNotFoundError" after installation

**Solution:**
```bash
# Verify correct environment is active
conda activate multi-agent-economy
which python  # Should point to conda env

# Verify package is installed
pip list | grep package-name

# If missing, reinstall
poetry install --no-root
```

### Issue: Jupyter kernel doesn't see installed packages

**Solution:**
```bash
# Register kernel with Jupyter
python -m ipykernel install --user --name=multi-agent-economy --display-name="Multi-Agent Economy"

# Restart JupyterLab and select the kernel
jupyter lab
```

### Issue: Poetry lock file takes forever to resolve

**Solution:**
```bash
# Use experimental installer (faster)
poetry config installer.parallel true

# Increase timeout
poetry config installer.timeout 600

# Clear cache and retry
poetry cache clear . --all
poetry lock --no-update
```

---

## 🔄 Updating Dependencies

### Update Conda Packages

```bash
# Update all conda packages
conda update --all

# Or update specific package
conda update numpy

# Export updated environment
conda env export > environment.yml --no-builds
```

### Update Poetry Packages

```bash
# Update all poetry packages to latest compatible versions
poetry update

# Update specific package
poetry update langchain

# Update and regenerate lock file
poetry lock --no-update
```

---

## 📊 Environment Information

### Check Current Environment

```bash
# Show active conda environment
conda info --envs

# Show all installed packages (conda + pip)
conda list

# Show only pip packages
pip list

# Show only poetry-managed packages
poetry show

# Export environment
conda env export > current-environment.yml
```

---

## 🎯 Best Practices

### ✅ DO:
- Always activate conda environment first: `conda activate multi-agent-economy`
- Use conda for scientific packages: numpy, scipy, pandas, matplotlib
- Use poetry for pure Python packages: langchain, anthropic, streamlit
- Commit `poetry.lock` to git for reproducibility
- Update `environment.yml` when adding conda packages
- Run `poetry lock` after manual edits to `pyproject.toml`

### ❌ DON'T:
- Don't install scientific packages via pip if they're available in conda
- Don't use `conda install` for pure Python packages (use poetry)
- Don't delete `poetry.lock` (it ensures reproducibility)
- Don't mix `pip install` and `poetry add` randomly
- Don't create virtualenvs manually (conda env is enough)

---

## 🌐 Environment Variables

```bash
# Copy example environment file
cp .env.example .env

# Edit with your API keys
nano .env

# Required variables:
# OPENAI_API_KEY=your-key
# ANTHROPIC_API_KEY=your-key
# LANGCHAIN_API_KEY=your-key
# GCP_PROJECT_ID=your-project
```

---

## 🚀 Quick Commands Reference

```bash
# === ENVIRONMENT MANAGEMENT ===
conda activate multi-agent-economy      # Activate environment
conda deactivate                         # Deactivate environment
conda env list                           # List all environments

# === PACKAGE MANAGEMENT ===
poetry add <package>                     # Add new package
poetry remove <package>                  # Remove package
poetry update                            # Update all packages
poetry show                              # List installed packages
poetry show --tree                       # Show dependency tree

# === RUNNING THE PROJECT ===
poetry run python scripts/run_simulation.py   # Run script
poetry run streamlit run app/main.py          # Run Streamlit app
poetry run pytest tests/                      # Run tests

# === DEVELOPMENT ===
poetry run black src/                    # Format code
poetry run ruff src/                     # Lint code
poetry run mypy src/                     # Type check
poetry run pytest --cov=src              # Test with coverage
```

---

## 📚 Additional Resources

- **Conda Documentation:** https://docs.conda.io/
- **Poetry Documentation:** https://python-poetry.org/docs/
- **Managing Conda and Pip:** https://docs.conda.io/projects/conda/en/latest/user-guide/tasks/manage-environments.html#using-pip-in-an-environment

---

## ✅ Verification Checklist

After setup, verify everything works:

- [ ] Conda environment created: `conda env list | grep multi-agent-economy`
- [ ] Python 3.11 installed: `python --version`
- [ ] Conda packages installed: `conda list | grep numpy`
- [ ] Poetry configured: `cat poetry.toml` shows `create = false`
- [ ] Poetry dependencies installed: `poetry show | grep langchain`
- [ ] Imports work: `python -c "import numpy, langchain, mesa"`
- [ ] Tests run: `pytest tests/ --collect-only` (even if no tests yet)
- [ ] Jupyter kernel available: `jupyter kernelspec list | grep multi-agent-economy`

---

**Setup complete! You're ready to start building the multi-agent economy simulation.** 🎉

For next steps, see [ROADMAP.md](ROADMAP.md) - Phase 1: Foundation & Design.
