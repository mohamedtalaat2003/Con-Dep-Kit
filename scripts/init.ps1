param(
    [ValidateSet('', 'ci', 'docker', 'ssh', 'kubernetes', 'azure', 'aws')]
    [string]$Target = '',
    [string]$DotnetVersion = '',
    [string]$ImageName = '',
    [string]$Registry = 'ghcr.io',
    [string]$Environment = 'production',
    [string]$AzureApp = '',
    [string]$AwsRegion = 'us-east-1',
    [string]$SshTarget = '/var/www/app',
    [string]$OutputPath = '.github/workflows/cicd.yml',
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$KitRepo = 'mohamedtalaat2003/Con-Dep-Kit'
$KitRef = 'v1'

function Detect-DotnetVersion {
    if (Test-Path 'global.json') {
        $raw = Get-Content 'global.json' -Raw
        if ($raw -match '"version"\s*:\s*"(\d+\.\d+)') {
            return "$($Matches[1]).x"
        }
    }

    $csproj = Get-ChildItem -Filter '*.csproj' -Recurse -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($csproj) {
        $content = Get-Content $csproj.FullName -Raw
        if ($content -match '<TargetFramework(s)?>net(\d+\.\d+)') {
            return "$($Matches[2]).x"
        }
    }

    return '10.0.x'
}

function Detect-DefaultTarget {
    if ((Test-Path 'k8s') -or (Test-Path 'kubernetes') -or (Test-Path 'manifests')) {
        return 'kubernetes'
    }
    if (Get-ChildItem -Filter 'Dockerfile' -Recurse -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1) {
        return 'docker'
    }
    return 'ci'
}

function Read-WithDefault([string]$Prompt, [string]$Default) {
    $ans = Read-Host "$Prompt [$Default]"
    if ([string]::IsNullOrWhiteSpace($ans)) { return $Default }
    return $ans.Trim()
}

if ([string]::IsNullOrWhiteSpace($DotnetVersion)) {
    $DotnetVersion = Detect-DotnetVersion
}

if ([string]::IsNullOrWhiteSpace($Target)) {
    $defaultTarget = Detect-DefaultTarget
    Write-Host "Detected .NET SDK: $DotnetVersion"
    Write-Host "Available targets: ci, docker, ssh, kubernetes, azure, aws"
    $Target = Read-WithDefault 'Select deploy target' $defaultTarget

    if ($Target -in @('docker', 'kubernetes', 'aws')) {
        $repoName = (Split-Path -Leaf (Get-Location)).ToLowerInvariant()
        $defaultImg = if ($ImageName) { $ImageName } else { $repoName }
        $ImageName = Read-WithDefault 'Container image name' $defaultImg
    }
    if ($Target -eq 'azure' -and [string]::IsNullOrWhiteSpace($AzureApp)) {
        $AzureApp = Read-WithDefault 'Azure Web App name' 'my-azure-webapp'
    }
    if ($Target -eq 'ssh') {
        $SshTarget = Read-WithDefault 'Remote SSH deploy directory' $SshTarget
    }
    if ($Target -ne 'ci') {
        $Environment = Read-WithDefault 'Deployment environment' $Environment
    }
}

$Target = $Target.ToLowerInvariant()
if ($Target -notin @('ci', 'docker', 'ssh', 'kubernetes', 'azure', 'aws')) {
    throw "Invalid target '$Target'. Must be one of: ci, docker, ssh, kubernetes, azure, aws."
}

$resolvedOutput = [System.IO.Path]::GetFullPath($OutputPath, (Get-Location).Path)
if ((Test-Path $resolvedOutput) -and (-not $Force)) {
    throw "'$OutputPath' already exists. Pass -Force to overwrite."
}

$dir = Split-Path -Parent $resolvedOutput
if ($dir -and -not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

if ($Target -eq 'ci') {
    $yaml = @"
name: CI

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  ci:
    uses: $KitRepo/.github/workflows/dotnet-ci.yml@$KitRef
    with:
      dotnet-version: '$DotnetVersion'
"@
}
else {
    $lines = @(
        'name: CI/CD',
        '',
        'on:',
        '  push:',
        '    branches: [ main ]',
        '  pull_request:',
        '    branches: [ main ]',
        '',
        'jobs:',
        '  cicd:',
        "    uses: $KitRepo/.github/workflows/dotnet-cicd.yml@$KitRef",
        '    with:',
        "      dotnet-version: '$DotnetVersion'",
        "      deploy-target: '$Target'",
        "      environment: '$Environment'"
    )

    switch ($Target) {
        'docker' {
            $lines += "      registry: '$Registry'"
            if ($ImageName) { $lines += "      image-name: '$ImageName'" }
        }
        'kubernetes' {
            $lines += "      registry: '$Registry'"
            if ($ImageName) { $lines += "      image-name: '$ImageName'" }
        }
        'ssh' {
            $lines += "      ssh-target: '$SshTarget'"
        }
        'azure' {
            if ($AzureApp) { $lines += "      azure-app-name: '$AzureApp'" }
        }
        'aws' {
            $lines += "      aws-region: '$AwsRegion'"
            if ($ImageName) { $lines += "      image-name: '$ImageName'" }
        }
    }

    $lines += '    secrets: inherit'
    $yaml = $lines -join "`n"
}

[System.IO.File]::WriteAllText($resolvedOutput, $yaml + "`n", [System.Text.UTF8Encoding]::new($false))

Write-Host ""
Write-Host "Generated '$OutputPath' using Con-Dep-Kit (@$KitRef)." -ForegroundColor Green
Write-Host ""
Write-Host "Required GitHub Repository Secrets (Settings -> Secrets and variables -> Actions):"
switch ($Target) {
    'ci'         { Write-Host '  - None required.' }
    'docker'     { Write-Host '  - Optional: DOCKER_USERNAME, DOCKER_PASSWORD (defaults to GITHUB_TOKEN for ghcr.io)' }
    'kubernetes' { Write-Host '  - Required: KUBECONFIG'; Write-Host '  - Optional: DOCKER_USERNAME, DOCKER_PASSWORD' }
    'ssh'        { Write-Host '  - Required: DEPLOY_HOST, DEPLOY_USER, DEPLOY_KEY' }
    'azure'      { Write-Host '  - Required: AZURE_WEBAPP_PUBLISH_PROFILE' }
    'aws'        { Write-Host '  - Required: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY' }
}
Write-Host ""
Write-Host "Next steps: git add $OutputPath && git commit -m `"ci: add Con-Dep-Kit pipeline`" && git push"
