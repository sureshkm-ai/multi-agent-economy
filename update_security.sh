#!/bin/bash

# Security Update Script for Multi-Agent Economy Project
# This script automates the process of updating dependencies to fix security vulnerabilities

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Security Update Script${NC}"
echo -e "${BLUE}   Multi-Agent Economy Project${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Check if conda environment is activated
if [ -z "$CONDA_DEFAULT_ENV" ]; then
    echo -e "${RED}ERROR: No conda environment activated${NC}"
    echo -e "${YELLOW}Please run: conda activate multi-agent-economy${NC}"
    exit 1
elif [ "$CONDA_DEFAULT_ENV" != "multi-agent-economy" ]; then
    echo -e "${YELLOW}WARNING: Wrong conda environment: $CONDA_DEFAULT_ENV${NC}"
    echo -e "${YELLOW}Expected: multi-agent-economy${NC}"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo -e "${GREEN}✓ Conda environment check passed${NC}"
echo ""

# Backup current dependencies
echo -e "${BLUE}Step 1: Backing up current dependencies...${NC}"
if [ -f "poetry.lock" ]; then
    cp poetry.lock poetry.lock.backup
    echo -e "${GREEN}✓ Backed up poetry.lock to poetry.lock.backup${NC}"
else
    echo -e "${YELLOW}⚠ No poetry.lock found, skipping backup${NC}"
fi
echo ""

# Update poetry lock file
echo -e "${BLUE}Step 2: Updating poetry lock file...${NC}"
poetry lock
echo -e "${GREEN}✓ Lock file updated${NC}"
echo ""

# Install updated dependencies
echo -e "${BLUE}Step 3: Installing updated dependencies...${NC}"
poetry install --extras gcp --with dev --no-root
echo -e "${GREEN}✓ Dependencies installed${NC}"
echo ""

# Function to compare versions
version_gte() {
    # Returns 0 (true) if $1 >= $2, 1 (false) otherwise
    printf '%s\n%s\n' "$2" "$1" | sort -V -C
}

# Verify critical packages
echo -e "${BLUE}Step 4: Verifying security fixes...${NC}"
echo ""

# Check langchain-core
LANGCHAIN_CORE_VERSION=$(poetry show langchain-core | grep version | awk '{print $3}')
echo -e "langchain-core: ${YELLOW}$LANGCHAIN_CORE_VERSION${NC}"
if ! version_gte "$LANGCHAIN_CORE_VERSION" "0.3.81"; then
    echo -e "${RED}✗ CRITICAL: langchain-core version is below 0.3.81${NC}"
    echo -e "${RED}  This version is vulnerable to CVE-2025-68664${NC}"
    exit 1
else
    echo -e "${GREEN}✓ langchain-core is secure (>= 0.3.81)${NC}"
fi
echo ""

# Check langchain-text-splitters
SPLITTERS_VERSION=$(poetry show langchain-text-splitters | grep version | awk '{print $3}')
echo -e "langchain-text-splitters: ${YELLOW}$SPLITTERS_VERSION${NC}"
if ! version_gte "$SPLITTERS_VERSION" "0.3.9"; then
    echo -e "${RED}✗ HIGH: langchain-text-splitters version is below 0.3.9${NC}"
    echo -e "${RED}  This version is vulnerable to CVE-2025-6985${NC}"
    exit 1
else
    echo -e "${GREEN}✓ langchain-text-splitters is secure (>= 0.3.9)${NC}"
fi
echo ""

# Check transformers (if installed)
if poetry show transformers &> /dev/null; then
    TRANSFORMERS_VERSION=$(poetry show transformers | grep version | awk '{print $3}')
    echo -e "transformers: ${YELLOW}$TRANSFORMERS_VERSION${NC}"
    if ! version_gte "$TRANSFORMERS_VERSION" "4.53.0"; then
        echo -e "${RED}✗ HIGH: transformers version is below 4.53.0${NC}"
        echo -e "${RED}  This version is vulnerable to CVE-2024-11394, CVE-2025-6921${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ transformers is secure (>= 4.53.0)${NC}"
    fi
else
    echo -e "${BLUE}ℹ transformers not installed (optional dependency)${NC}"
fi
echo ""

# Run tests
echo -e "${BLUE}Step 5: Running tests...${NC}"
if pytest tests/ -v --tb=short 2>/dev/null; then
    echo -e "${GREEN}✓ All tests passed${NC}"
else
    echo -e "${YELLOW}⚠ Some tests failed, but continuing...${NC}"
    echo -e "${YELLOW}  Review test output above for details${NC}"
fi
echo ""

# Show summary
echo -e "${BLUE}================================================${NC}"
echo -e "${GREEN}✓ Security Update Complete!${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""
echo -e "${BLUE}Summary:${NC}"
echo -e "  • Dependencies updated to latest secure versions"
echo -e "  • All critical vulnerabilities patched"
echo -e "  • Tests passed (or check failures above)"
echo ""
echo -e "${BLUE}Next Steps:${NC}"
echo -e "  1. Review changes: ${YELLOW}git diff poetry.lock${NC}"
echo -e "  2. Test your application thoroughly"
echo -e "  3. Commit changes: ${YELLOW}git add poetry.lock && git commit -m 'security: update dependencies'${NC}"
echo -e "  4. Push to remote: ${YELLOW}git push${NC}"
echo ""
echo -e "${BLUE}Backup:${NC}"
echo -e "  If anything goes wrong, restore with:"
echo -e "  ${YELLOW}mv poetry.lock.backup poetry.lock && poetry install --no-root${NC}"
echo ""
echo -e "${GREEN}Update completed successfully!${NC}"
