#!/usr/bin/env bash
set -euo pipefail

# Con-Dep-Kit one-line CI/CD bootstrapper
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/mohamedtalaat2003/Con-Dep-Kit/v1/scripts/init.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/mohamedtalaat2003/Con-Dep-Kit/v1/scripts/init.sh | bash -s -- --target docker --image my-app --env production

KIT_REPO="mohamedtalaat2003/Con-Dep-Kit"
KIT_REF="v1"

TARGET=""
DOTNET_VERSION=""
IMAGE_NAME=""
REGISTRY="ghcr.io"
ENVIRONMENT="production"
AZURE_APP=""
AWS_REGION="us-east-1"
SSH_TARGET="/var/www/app"
OUTPUT_PATH=".github/workflows/cicd.yml"
FORCE="false"

usage() {
  cat << 'EOF'
Con-Dep-Kit Bootstrapper

Options:
  --target <target>      ci, docker, ssh, kubernetes, azure, or aws
  --dotnet <version>     .NET SDK version (e.g. 10.0.x, 9.0.x, 8.0.x)
  --image <name>         Container image name (for docker, kubernetes, aws)
  --registry <url>       Container registry (default: ghcr.io)
  --env <name>           Deployment environment (default: production)
  --azure-app <name>     Azure Web App name (for azure)
  --aws-region <region>  AWS region (default: us-east-1)
  --ssh-target <path>    Remote path on VPS (default: /var/www/app)
  --output <path>        Workflow file path (default: .github/workflows/cicd.yml)
  --force                Overwrite existing workflow file
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)      TARGET="${2:-}"; shift 2 ;;
    --dotnet)      DOTNET_VERSION="${2:-}"; shift 2 ;;
    --image)       IMAGE_NAME="${2:-}"; shift 2 ;;
    --registry)    REGISTRY="${2:-}"; shift 2 ;;
    --env)         ENVIRONMENT="${2:-}"; shift 2 ;;
    --azure-app)   AZURE_APP="${2:-}"; shift 2 ;;
    --aws-region)  AWS_REGION="${2:-}"; shift 2 ;;
    --ssh-target)  SSH_TARGET="${2:-}"; shift 2 ;;
    --output)      OUTPUT_PATH="${2:-}"; shift 2 ;;
    --force)       FORCE="true"; shift ;;
    -h|--help)     usage; exit 0 ;;
    *)             echo "Error: Unknown option '$1'." >&2; usage; exit 1 ;;
  esac
done

detect_dotnet_version() {
  if [[ -f "global.json" ]]; then
    local sdk_ver
    sdk_ver=$(grep -oE '"version"[[:space:]]*:[[:space:]]*"[0-9]+\.[0-9]+' global.json | head -n 1 | grep -oE '[0-9]+\.[0-9]+' || true)
    if [[ -n "$sdk_ver" ]]; then
      echo "${sdk_ver}.x"
      return
    fi
  fi

  local tfm
  tfm=$(grep -rhoE '<TargetFramework(s)?>net[0-9]+\.[0-9]+' --include="*.csproj" . 2>/dev/null | head -n 1 | grep -oE '[0-9]+\.[0-9]+' || true)
  if [[ -n "$tfm" ]]; then
    echo "${tfm}.x"
    return
  fi

  echo "10.0.x"
}

detect_default_target() {
  if [[ -d "k8s" || -d "kubernetes" || -d "manifests" ]]; then
    echo "kubernetes"
  elif find . -maxdepth 3 -name "Dockerfile" -print -quit 2>/dev/null | grep -q .; then
    echo "docker"
  else
    echo "ci"
  fi
}

prompt_user() {
  local prompt="$1"
  local default="$2"
  local reply=""
  if [[ -e /dev/tty ]]; then
    read -r -p "$prompt [$default]: " reply < /dev/tty || true
  fi
  echo "${reply:-$default}"
}

if [[ -z "$DOTNET_VERSION" ]]; then
  DOTNET_VERSION=$(detect_dotnet_version)
fi

if [[ -z "$TARGET" ]]; then
  DEFAULT_TARGET=$(detect_default_target)
  echo "Detected .NET SDK: $DOTNET_VERSION"
  echo "Available targets: ci, docker, ssh, kubernetes, azure, aws"
  TARGET=$(prompt_user "Select deploy target" "$DEFAULT_TARGET")

  if [[ "$TARGET" == "docker" || "$TARGET" == "kubernetes" || "$TARGET" == "aws" ]]; then
    REPO_DIR_NAME=$(basename "$PWD" | tr '[:upper:]' '[:lower:]')
    IMAGE_NAME=$(prompt_user "Container image name" "${IMAGE_NAME:-$REPO_DIR_NAME}")
  fi

  if [[ "$TARGET" == "azure" && -z "$AZURE_APP" ]]; then
    AZURE_APP=$(prompt_user "Azure Web App name" "my-azure-webapp")
  fi

  if [[ "$TARGET" == "ssh" ]]; then
    SSH_TARGET=$(prompt_user "Remote SSH deploy directory" "$SSH_TARGET")
  fi

  if [[ "$TARGET" != "ci" ]]; then
    ENVIRONMENT=$(prompt_user "Deployment environment" "$ENVIRONMENT")
  fi
fi

TARGET="${TARGET,,}"
case "$TARGET" in
  ci|docker|ssh|kubernetes|azure|aws) ;;
  *)
    echo "Error: Invalid target '$TARGET'. Must be one of: ci, docker, ssh, kubernetes, azure, aws." >&2
    exit 1
    ;;
esac

if [[ -e "$OUTPUT_PATH" && "$FORCE" != "true" ]]; then
  echo "Error: '$OUTPUT_PATH' already exists. Pass --force to overwrite." >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT_PATH")"

if [[ "$TARGET" == "ci" ]]; then
  cat > "$OUTPUT_PATH" << EOF
name: CI

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  ci:
    uses: ${KIT_REPO}/.github/workflows/dotnet-ci.yml@${KIT_REF}
    with:
      dotnet-version: '${DOTNET_VERSION}'
EOF
else
  {
    cat << EOF
name: CI/CD

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  cicd:
    uses: ${KIT_REPO}/.github/workflows/dotnet-cicd.yml@${KIT_REF}
    with:
      dotnet-version: '${DOTNET_VERSION}'
      deploy-target: '${TARGET}'
      environment: '${ENVIRONMENT}'
EOF
    case "$TARGET" in
      docker)
        echo "      registry: '${REGISTRY}'"
        [[ -n "$IMAGE_NAME" ]] && echo "      image-name: '${IMAGE_NAME}'"
        ;;
      kubernetes)
        echo "      registry: '${REGISTRY}'"
        [[ -n "$IMAGE_NAME" ]] && echo "      image-name: '${IMAGE_NAME}'"
        ;;
      ssh)
        echo "      ssh-target: '${SSH_TARGET}'"
        ;;
      azure)
        [[ -n "$AZURE_APP" ]] && echo "      azure-app-name: '${AZURE_APP}'"
        ;;
      aws)
        echo "      aws-region: '${AWS_REGION}'"
        [[ -n "$IMAGE_NAME" ]] && echo "      image-name: '${IMAGE_NAME}'"
        ;;
    esac
    echo "    secrets: inherit"
  } > "$OUTPUT_PATH"
fi

echo ""
echo "Generated '$OUTPUT_PATH' using Con-Dep-Kit (@${KIT_REF})."
echo ""
echo "Required GitHub Repository Secrets (Settings -> Secrets and variables -> Actions):"
case "$TARGET" in
  ci)
    echo "  - None required."
    ;;
  docker)
    echo "  - Optional: DOCKER_USERNAME, DOCKER_PASSWORD (defaults to GITHUB_TOKEN for ghcr.io)"
    ;;
  kubernetes)
    echo "  - Required: KUBECONFIG"
    echo "  - Optional: DOCKER_USERNAME, DOCKER_PASSWORD (defaults to GITHUB_TOKEN for ghcr.io)"
    ;;
  ssh)
    echo "  - Required: DEPLOY_HOST, DEPLOY_USER, DEPLOY_KEY"
    ;;
  azure)
    echo "  - Required: AZURE_WEBAPP_PUBLISH_PROFILE"
    ;;
  aws)
    echo "  - Required: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY"
    ;;
esac
echo ""
echo "Next steps: git add $OUTPUT_PATH && git commit -m \"ci: add Con-Dep-Kit pipeline\" && git push"
