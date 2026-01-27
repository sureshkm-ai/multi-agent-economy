# Security Advisory - January 2026

## 🚨 Critical Security Updates

This document details the security vulnerabilities that have been fixed in this update.

---

## Summary

**Total Vulnerabilities Fixed:** 4+  
**Severity Breakdown:**
- 🔴 **CRITICAL:** 1 (langchain-core)
- 🟠 **HIGH:** 2 (transformers, langchain-text-splitters)
- 🟡 **MEDIUM:** 1+ (transformers ReDoS)

---

## Vulnerability Details

### 1. CVE-2025-68664 - langchain-core (CRITICAL)
**Package:** langchain-core  
**Severity:** CRITICAL  
**Affected Version:** 0.3.63 and below  
**Fixed Version:** 0.3.81, 1.2.5  
**Vulnerability:** Arbitrary code execution via serialization injection

**Description:**
LangChain Core allowed arbitrary code execution through deserialization of untrusted data. An attacker could inject malicious serialized objects that execute arbitrary code when deserialized by the application.

**Impact:**
- Remote code execution
- Complete system compromise
- Data exfiltration
- Privilege escalation

**Fix Applied:**
```toml
langchain-core = ">=0.3.81"  # Previously: ^0.3.0
```

**Mitigation:**
Update immediately. If update is not possible:
- Never deserialize untrusted data
- Validate all serialized inputs
- Run in sandboxed environment

---

### 2. CVE-2024-11394 - transformers (HIGH)
**Package:** transformers  
**Severity:** HIGH  
**Affected Version:** 4.46.3 and below  
**Fixed Version:** 4.48.0, 4.53.0  
**Vulnerability:** Hugging Face Transformers Trax Model Deserialization of Untrusted Data RCE

**Description:**
Transformers library allowed deserialization of untrusted data in Trax models, leading to potential remote code execution when loading models from untrusted sources.

**Impact:**
- Remote code execution via malicious model files
- System compromise when loading models
- Data theft

**Fix Applied:**
```toml
transformers = {version = ">=4.53.0", optional = true}  # Previously: ^4.46.0
```

**Mitigation:**
- Only load models from trusted sources
- Verify model checksums before loading
- Use model scanning tools

---

### 3. CVE-2025-6985 - langchain-text-splitters (HIGH)
**Package:** langchain-text-splitters  
**Severity:** HIGH  
**Affected Version:** 0.3.8 and below  
**Fixed Version:** 0.3.9  
**Vulnerability:** XXE (XML External Entity) Vulnerability

**Description:**
The text splitters component was vulnerable to XXE attacks when processing XML documents, allowing attackers to read arbitrary files, cause denial of service, or execute server-side request forgery.

**Impact:**
- File disclosure (read /etc/passwd, config files, etc.)
- Denial of Service
- Server-Side Request Forgery (SSRF)
- Internal network scanning

**Fix Applied:**
```toml
langchain-text-splitters = ">=0.3.9"  # New dependency, explicitly added
```

**Mitigation:**
- Disable XML external entity processing
- Sanitize XML input
- Use safe XML parsers

---

### 4. CVE-2025-6921 - transformers (MEDIUM)
**Package:** transformers  
**Severity:** MEDIUM  
**Affected Version:** 4.46.3 and below  
**Fixed Version:** 4.53.0  
**Vulnerability:** Regular Expression Denial of Service (ReDoS)

**Description:**
Certain regular expressions in transformers could be exploited to cause catastrophic backtracking, leading to denial of service through CPU exhaustion.

**Impact:**
- Denial of Service
- Application hang/freeze
- CPU exhaustion
- Reduced availability

**Fix Applied:**
```toml
transformers = {version = ">=4.53.0", optional = true}  # Previously: ^4.46.0
```

**Mitigation:**
- Input validation and length limits
- Timeout mechanisms for regex operations
- Rate limiting

---

## Additional Security Improvements

Beyond fixing the reported CVEs, we've also updated all dependencies to their latest stable versions to address any unreported vulnerabilities and improve overall security posture:

### Updated LangChain Ecosystem
- `langchain`: 0.3.0 → 0.3.20
- `langchain-community`: 0.3.0 → 0.3.20
- `langchain-anthropic`: 0.3.0 → 0.3.5
- `langchain-openai`: 0.2.0 → 0.3.0
- `langchain-google-genai`: 2.0.0 → 2.0.8
- `langgraph`: 0.2.0 → 0.2.60
- `langsmith`: 0.2.0 → 0.2.21

### Updated LLM Provider SDKs
- `anthropic`: 0.39.0 → 0.40.0
- `openai`: 1.54.0 → 1.59.0
- `google-generativeai`: 0.8.0 → 0.8.3

### Updated Data & Web Frameworks
- `pydantic`: 2.9.0 → 2.10.0
- `streamlit`: 1.40.0 → 1.41.0
- `fastapi`: 0.115.0 → 0.115.6
- `sqlalchemy`: 2.0.0 → 2.0.36

### Updated Cloud SDKs
- `google-cloud-aiplatform`: 1.70.0 → 1.77.0
- `boto3`: 1.35.0 → 1.36.0
- `azure-storage-blob`: 12.24.0 → 12.25.0

---

## How to Update

### Method 1: Full Update (Recommended)

```bash
# 1. Activate your conda environment
conda activate multi-agent-economy

# 2. Pull latest changes
git pull origin main

# 3. Update dependencies
poetry lock
poetry install --extras gcp --with dev --no-root

# 4. Verify security fixes
poetry show langchain-core  # Should show >= 0.3.81
poetry show transformers    # Should show >= 4.53.0
poetry show langchain-text-splitters  # Should show >= 0.3.9

# 5. Run tests
make test
```

### Method 2: Manual Version Pins

If you need to update specific packages only:

```bash
# Update critical packages
poetry add "langchain-core>=0.3.81"
poetry add "langchain-text-splitters>=0.3.9"
poetry add "transformers>=4.53.0" --optional advanced

# Regenerate lock file
poetry lock

# Install
poetry install --no-root
```

### Method 3: Emergency Hotfix

If you cannot do a full dependency update:

```bash
# Minimum security fixes only
pip install --upgrade langchain-core>=0.3.81
pip install --upgrade langchain-text-splitters>=0.3.9
pip install --upgrade transformers>=4.53.0  # If using transformers
```

---

## Verification

After updating, verify that vulnerabilities are fixed:

```bash
# Check installed versions
poetry show | grep langchain-core
poetry show | grep langchain-text-splitters
poetry show | grep transformers

# Run security scan (if you have safety or bandit installed)
poetry run bandit -r src/

# Or use pip-audit
pip install pip-audit
pip-audit

# Or use trivy (if using Docker)
trivy fs .
```

---

## CI/CD Updates

### GitHub Actions

Update your CI workflow to fail on security vulnerabilities:

```yaml
# .github/workflows/security-scan.yml
name: Security Scan

on: [push, pull_request]

jobs:
  security:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.11'
      
      - name: Install dependencies
        run: |
          pip install poetry pip-audit
          poetry install --no-root
      
      - name: Run security audit
        run: pip-audit
      
      - name: Run Bandit
        run: poetry run bandit -r src/
```

### Pre-commit Hooks

Add security checks to pre-commit:

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/PyCQA/bandit
    rev: 1.7.5
    hooks:
      - id: bandit
        args: ['-r', 'src/']
  
  - repo: https://github.com/Lucas-C/pre-commit-hooks-safety
    rev: v1.3.1
    hooks:
      - id: python-safety-dependencies-check
```

---

## Best Practices Going Forward

### 1. Regular Dependency Updates
```bash
# Run weekly
poetry update
poetry lock
make test
```

### 2. Automated Security Scanning
- Enable Dependabot on GitHub
- Run `pip-audit` in CI/CD
- Use Trivy for container scanning
- Subscribe to security advisories

### 3. Dependency Pinning Strategy
- Use `>=` for security-critical packages (langchain-core, transformers)
- Use `^` for stable libraries
- Lock with `poetry.lock` for reproducibility
- Review updates in PRs before merging

### 4. Monitor Security Feeds
- GitHub Security Advisories: https://github.com/advisories
- Python Package Index: https://pypi.org/security/
- LangChain Security: https://github.com/langchain-ai/langchain/security
- CVE Database: https://cve.mitre.org/

---

## Contact & Reporting

### Report New Vulnerabilities

If you discover a security vulnerability in this project:

1. **DO NOT** open a public issue
2. Email: msk88.in@gmail.com with subject "SECURITY:"
3. Include:
   - Description of vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Questions

For questions about this security advisory:
- Open a discussion: https://github.com/sureshkm-ai/multi-agent-economy/discussions
- Email: msk88.in@gmail.com

---

## Timeline

| Date | Action |
|------|--------|
| 2026-01-26 | Vulnerabilities identified in PR |
| 2026-01-26 | Security patches applied to dependencies |
| 2026-01-26 | pyproject.toml updated with fixed versions |
| 2026-01-26 | Security advisory published |
| 2026-01-27 | CI/CD updated with security checks |

---

## Acknowledgments

- **Trivy** for vulnerability scanning
- **GitHub Security Advisory Database** for CVE tracking
- **LangChain Team** for rapid security response
- **Hugging Face Team** for transformers security patches

---

## References

- [CVE-2025-68664](https://nvd.nist.gov/vuln/detail/CVE-2025-68664)
- [CVE-2024-11394](https://nvd.nist.gov/vuln/detail/CVE-2024-11394)
- [CVE-2025-6985](https://nvd.nist.gov/vuln/detail/CVE-2025-6985)
- [CVE-2025-6921](https://nvd.nist.gov/vuln/detail/CVE-2025-6921)
- [LangChain Security Policy](https://github.com/langchain-ai/langchain/security/policy)
- [Hugging Face Security](https://huggingface.co/docs/hub/security)

---

**Status:** ✅ All vulnerabilities patched  
**Last Updated:** January 26, 2026  
**Next Review:** February 26, 2026
