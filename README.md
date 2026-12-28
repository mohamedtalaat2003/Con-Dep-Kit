# Con-Dep-Kit (Continuous Deployment Kit) 

[![Validate & Test Kit](https://github.com/mohamedtalaat2003/Con-Dep-Kit/actions/workflows/test-kit.yml/badge.svg)](https://github.com/mohamedtalaat2003/Con-Dep-Kit/actions/workflows/test-kit.yml)
[![GitHub release](https://img.shields.io/github/v/release/mohamedtalaat2003/Con-Dep-Kit?include_prereleases&style=flat-square)](https://github.com/mohamedtalaat2003/Con-Dep-Kit/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Con-Dep-Kit** provides composable GitHub Actions and turnkey, reusable workflows for .NET applications. Run enterprise-grade CI/CD pipelines in **one line of YAML** or mix-and-match modular actions for custom workflows.

---

##  Quickstart: CI/CD in 1 Line

### Option A: One-Line CLI Bootstrapper (Recommended)
Run this inside your .NET repository to auto-detect your SDK/project and generate `.github/workflows/cicd.yml`:

**Linux / macOS:**
```bash
curl -fsSL https://raw.githubusercontent.com/mohamedtalaat2003/Con-Dep-Kit/v1/scripts/init.sh | bash
```

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/mohamedtalaat2003/Con-Dep-Kit/v1/scripts/init.ps1 | iex
```

**Non-interactive (flags):**
```bash
curl -fsSL https://raw.githubusercontent.com/mohamedtalaat2003/Con-Dep-Kit/v1/scripts/init.sh | bash -s -- --target docker --image my-app --env production
```

---

### Option B: Manual Workflow File
Create a file at `.github/workflows/cicd.yml` in your .NET repository:

### 1. Pure CI (Build, Test with Coverage, Artifacts)
```yaml
name: CI
on: [push, pull_request]

jobs:
  ci:
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-ci.yml@main
```

### 2. Full CI/CD with Docker (Build, Test, Build & Push Image)
```yaml
name: CI/CD
on:
  push:
    branches: [main]

jobs:
  cicd:
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-cicd.yml@main
    with:
      deploy-target: docker
      image-name: my-custom-app # Optional: defaults to your repo name
      # registry: docker.io    # Optional: defaults to ghcr.io
    secrets: inherit
```

### 3. CI/CD to VPS / Virtual Machine via SSH
```yaml
name: Deploy to VPS
on:
  push:
    branches: [main]

jobs:
  deploy:
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-cicd.yml@main
    with:
      deploy-target: ssh
      ssh-target: /var/www/myapp
      ssh-post-deploy: "sudo systemctl restart myapp"
    secrets: inherit
```
> **Required Secrets:** `DEPLOY_HOST`, `DEPLOY_USER`, `DEPLOY_KEY`

### 4. CI/CD to Kubernetes
```yaml
name: Deploy to K8s
on:
  push:
    branches: [main]

jobs:
  deploy:
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-cicd.yml@main
    with:
      deploy-target: kubernetes
      image-name: my-org/my-k8s-app
      k8s-manifests: k8s/  # Auto-detected if omitted (k8s/, kubernetes/, manifests/, deploy/)
      k8s-namespace: production
    secrets: inherit
```
> **Required Secrets:** `KUBECONFIG` (plus `DOCKER_USERNAME` / `DOCKER_PASSWORD` if not using GitHub Packages).

### 5. CI/CD to Azure App Service / Web App
```yaml
name: Deploy to Azure
on:
  push:
    branches: [main]

jobs:
  deploy:
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-cicd.yml@main
    with:
      deploy-target: azure
      azure-app-name: my-azure-webapp
    secrets: inherit
```
> **Required Secrets:** `AZURE_WEBAPP_PUBLISH_PROFILE` (downloaded from Azure Portal).

### 6. CI/CD to AWS (ECR & ECS)
```yaml
name: Deploy to AWS
on:
  push:
    branches: [main]

jobs:
  deploy:
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-cicd.yml@main
    with:
      deploy-target: aws
      aws-region: us-east-1
      image-name: my-ecr-repo
      aws-ecs-cluster: my-production-cluster # Optional
      aws-ecs-service: my-dotnet-service     # Optional
    secrets: inherit
```
> **Required Secrets:** `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`

### 7. Staging-to-Production Promotion (All 4 Stages)
Every run automatically executes **Build → Test → Security Scan (Secrets, NuGet CVEs, Container CVEs) → Deploy**. Use `environment` to gate production behind staging and manual approvals:
```yaml
name: Staging to Production
on:
  push:
    branches: [main]

jobs:
  staging:
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-cicd.yml@main
    with:
      deploy-target: docker
      environment: staging
      image-name: my-app
    secrets: inherit

  production:
    needs: staging
    uses: mohamedtalaat2003/Con-Dep-Kit/.github/workflows/dotnet-cicd.yml@main
    with:
      deploy-target: docker
      environment: production
      image-name: my-app
    secrets: inherit
```

---

##  What does `secrets: inherit` mean?

In GitHub Actions, when you call a reusable workflow (`uses: .../workflow.yml`), GitHub by default does **not** share any secrets for security reasons.

Instead of writing out every secret manually:
```yaml
# Without inherit (tedious and verbose):
secrets:
  DEPLOY_HOST: ${{ secrets.DEPLOY_HOST }}
  DEPLOY_USER: ${{ secrets.DEPLOY_USER }}
  DEPLOY_KEY: ${{ secrets.DEPLOY_KEY }}
```

You simply write:
```yaml
secrets: inherit
```
This automatically passes all repository secrets defined in your GitHub repository (`Settings -> Secrets and variables -> Actions`) to the workflow seamlessly.

---

## 🧰 Modular Composite Actions

You can also use each individual action directly inside your own existing workflow jobs:

| Action | Description | Documentation |
| :--- | :--- | :--- |
| `actions/setup-dotnet` | Installs .NET SDK (supports exact versions, globs like `10.0.x`, and multiple versions) | [Readme](actions/setup-dotnet/Readme.md) |
| `actions/restore` | Restores dependencies with automatic NuGet caching | [Readme](actions/restore/Readme.md) |
| `actions/build` | Builds solution/project with `--no-restore` and configuration options | [Readme](actions/build/Readme.md) |
| `actions/test` | Runs tests, supports filters, and collects XPlat code coverage | [Readme](actions/test/Readme.md) |
| `actions/security-scan` | Scans for leaked secrets (Gitleaks), vulnerable NuGet dependencies, and Docker CVEs (Trivy) | [Readme](actions/security-scan/Readme.md) |
| `actions/publish` | Publishes binaries to an output folder | [Readme](actions/publish/Readme.md) |
| `actions/release` | Creates a GitHub Release for a version tag with generated notes and attached publish output | [Readme](actions/release/Readme.md) |
| `actions/upload-artifact` | Uploads published outputs or test results as GitHub workflow artifacts | [Readme](actions/upload-artifact/Readme.md) |
| `actions/download-artifact` | Downloads previously stored artifacts for deployment stages | [Readme](actions/download-artifact/Readme.md) |
| `actions/docker-build` | Builds Docker image with auto-detection of Dockerfiles and smart fallbacks | [Readme](actions/docker-build/Readme.md) |
| `actions/docker-push` | Logs into any container registry (GHCR, Docker Hub, ACR, etc.) and pushes tags | [Readme](actions/docker-push/Readme.md) |
| `actions/kubernetes-deploy` | Applies Kubernetes manifests with automatic directory discovery and rollouts | [Readme](actions/kubernetes-deploy/Readme.md) |
| `actions/deploy` | SSH + Rsync / SCP deployment to VPS servers with post-deploy command execution | [Readme](actions/deploy/Readme.md) |

---

## ⚙️ Full Workflow Parameters (`dotnet-cicd.yml`)

### Inputs (`with:`)

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `dotnet-version` | `string` | `'10.0.x'` | .NET SDK version to install |
| `configuration` | `string` | `'Release'` | Build configuration (`Debug` or `Release`) |
| `working-directory` | `string` | `'.'` | Working directory for .NET CLI |
| `solution-path` | `string` | `''` | Path to `.sln` (auto-detected if omitted) |
| `project-path` | `string` | `''` | Path to `.csproj` (auto-detected if omitted) |
| `run-tests` | `boolean` | `true` | Whether to execute test projects |
| `collect-coverage` | `boolean` | `true` | Collect XPlat Code Coverage |
| `run-security-scan` | `boolean` | `true` | Run secret, NuGet vulnerability, and Docker CVE scans |
| `fail-on-vulnerabilities` | `boolean` | `true` | Fail the pipeline if secrets or vulnerabilities are found |
| `environment` | `string` | `'production'` | GitHub deployment environment (`staging`, `production`, etc.) for approval gates |
| `deploy-target` | `string` | `'none'` | Target: `none`, `docker`, `ssh`, `kubernetes`, `azure`, `aws` |
| `image-name` | `string` | `''` | Container image name (e.g. `my-app` or `myorg/myapp`). Defaults to repo name |
| `image-tag` | `string` | `''` | Container image tag (defaults to commit SHA) |
| `registry` | `string` | `'ghcr.io'` | Container registry (`ghcr.io`, `docker.io`, etc.) |
| `dockerfile` | `string` | `''` | Dockerfile path (auto-detected if omitted) |
| `docker-context` | `string` | `'.'` | Docker build context directory |
| `ssh-target` | `string` | `'/var/www/app'` | Target remote path on SSH server |
| `ssh-port` | `string` | `'22'` | SSH server port |
| `ssh-post-deploy` | `string` | `''` | Commands to execute remotely after file transfer |
| `k8s-manifests` | `string` | `''` | Manifests path (auto-detected if omitted) |
| `k8s-namespace` | `string` | `'default'` | Target Kubernetes namespace |
| `azure-app-name` | `string` | `''` | Azure Web App resource name |
| `aws-region` | `string` | `'us-east-1'` | AWS region for ECR and ECS |
| `aws-ecs-cluster` | `string` | `''` | Optional ECS cluster name to trigger rolling update |
| `aws-ecs-service` | `string` | `''` | Optional ECS service name to trigger rolling update |

---

##  Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/mohamedtalaat2003/Con-Dep-Kit/issues).

## 📄 License

Distributed under the [MIT](LICENSE) License.
