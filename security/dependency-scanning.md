# Dependency Scanning

## Quick Scan

Run the provided script to check both backend and frontend:

```bash
./scripts/security-scan.sh
```

## Python (backend/)

### pip-audit

The recommended tool for auditing Python dependencies against known vulnerabilities.

```bash
cd backend/
pip install pip-audit
pip-audit
```

To audit a requirements file directly:

```bash
pip-audit -r requirements.txt
```

### uv (if using uv as your package manager)

```bash
uv pip check
```

This checks for dependency conflicts but does not scan for CVEs. Pair with `pip-audit`.

### safety (alternative)

```bash
pip install safety
safety check --file requirements.txt
```

Note: `safety` requires a free API key for the latest vulnerability database since v3.

## Node.js (frontend/)

### npm audit

Built into npm. Run from the frontend directory:

```bash
cd frontend/
npm audit
```

Fix automatically where possible:

```bash
npm audit fix
```

For a detailed JSON report:

```bash
npm audit --json
```

### Severity filtering

Only fail CI on high/critical:

```bash
npm audit --audit-level=high
```

## CI Integration

Add to your CI pipeline (GitHub Actions example):

```yaml
- name: Audit Python dependencies
  run: |
    cd backend/
    pip install pip-audit
    pip-audit

- name: Audit Node dependencies
  run: |
    cd frontend/
    npm audit --audit-level=high
```

## Optional: Automated Scanning Services

### GitHub Dependabot

Add `.github/dependabot.yml` to get automated PRs for vulnerable dependencies:

```yaml
version: 2
updates:
  - package-ecosystem: pip
    directory: /backend
    schedule:
      interval: weekly
  - package-ecosystem: npm
    directory: /frontend
    schedule:
      interval: weekly
```

### Snyk

```bash
npm install -g snyk
snyk auth
snyk test --all-projects
```

Snyk supports both Python and Node.js and integrates with GitHub, GitLab, and CI systems.

### GitHub Code Scanning (CodeQL)

Free for public repos. Catches security issues in source code (not just dependencies). Enable via GitHub Settings > Code security and analysis.

## Recommended Cadence

| Action | Frequency |
|--------|-----------|
| `pip-audit` / `npm audit` | Every CI run |
| Dependabot PRs | Weekly (auto) |
| Full Snyk scan | Monthly or on release |
| Manual dependency review | Quarterly |
