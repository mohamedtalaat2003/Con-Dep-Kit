# Security Scan

Scan your .NET repository and Docker images for leaked secrets, vulnerable NuGet dependencies, and OS/library CVEs before deploying to production.

---

## Features

- **Secret Scanning (Gitleaks):** Detects accidentally committed API keys, tokens, passwords, and private keys.
- **Dependency Scanning (`.NET`):** Audits all direct and transitive NuGet packages against known CVEs (`dotnet list package --vulnerable --include-transitive`).
- **Container Image Scanning (Trivy):** Scans built Docker images for `HIGH` and `CRITICAL` CVEs before pushing to a registry.
- **Configurable Enforcement:** Fail the pipeline on findings by default, or switch to warning-only mode.

---

## Inputs

| Name | Description | Required | Default |
| :--- | :--- | :---: | :--- |
| `scan-secrets` | Scan working tree for leaked secrets using Gitleaks | ❌ | `'true'` |
| `scan-dependencies` | Scan .NET projects/solutions for vulnerable NuGet packages | ❌ | `'true'` |
| `image` | Optional Docker image reference (`name:tag`) to scan with Trivy | ❌ | `''` |
| `severity` | Trivy vulnerability severities to report/fail on | ❌ | `'HIGH,CRITICAL'` |
| `fail-on-vulnerabilities` | Fail the workflow if secrets or vulnerabilities are detected | ❌ | `'true'` |
| `working-directory` | Working directory for .NET dependency scan | ❌ | `'.'` |

---

## Examples

### Scan Secrets & .NET Dependencies

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/security-scan@v1
```

### Scan Built Docker Image Before Pushing

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/security-scan@v1
  with:
    scan-secrets: 'false'
    scan-dependencies: 'false'
    image: my-app:${{ github.sha }}
```
