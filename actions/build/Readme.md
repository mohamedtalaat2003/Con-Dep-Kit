# DotNet Build

Build .NET projects or solutions in GitHub Actions with a simple, flexible, and reusable composite action.

This action is designed for CI/CD pipelines and follows best practices such as:

- ✅ Single Responsibility Principle (SRP)
- ✅ No Restore (expects restore to be executed separately)
- ✅ Solution or Project support
- ✅ Automatic target discovery
- ✅ Additional MSBuild properties
- ✅ Custom command-line arguments
- ✅ Configurable verbosity
- ✅ Working directory support

---

## Features

- Build a solution (`*.sln`)
- Build a project (`*.csproj`)
- Automatic discovery when no path is provided
- Supports Release and Debug configurations
- Supports custom MSBuild properties
- Supports additional `dotnet build` arguments
- Designed for reusable CI/CD pipelines

---

<h2>Inputs</h2>

<table>
  <thead>
    <tr>
      <th>Name</th>
      <th>Description</th>
      <th>Required</th>
      <th>Default</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>solution-path</code></td>
      <td>Path or glob pattern to solution file(s).</td>
      <td>❌</td>
      <td><code>Auto Detect</code></td>
    </tr>
    <tr>
      <td><code>project-path</code></td>
      <td>Path or glob pattern to project file(s). Takes priority over <code>solution-path</code>.</td>
      <td>❌</td>
      <td><code>Auto Detect</code></td>
    </tr>
    <tr>
      <td><code>configuration</code></td>
      <td>Build configuration (<code>Release</code> or <code>Debug</code>).</td>
      <td>❌</td>
      <td><code>Release</code></td>
    </tr>
    <tr>
      <td><code>verbosity</code></td>
      <td>Build log verbosity.</td>
      <td>❌</td>
      <td><code>minimal</code></td>
    </tr>
    <tr>
      <td><code>properties</code></td>
      <td>Additional MSBuild properties. Specify one property per line.</td>
      <td>❌</td>
      <td>-</td>
    </tr>
    <tr>
      <td><code>arguments</code></td>
      <td>Additional arguments passed directly to <code>dotnet build</code>.</td>
      <td>❌</td>
      <td>-</td>
    </tr>
    <tr>
      <td><code>working-directory</code></td>
      <td>Working directory where the action executes.</td>
      <td>❌</td>
      <td><code>.</code></td>
    </tr>
  </tbody>
</table>

---

## How Target Resolution Works

The action resolves the build target in the following order:

1. `project-path`
2. `solution-path`
3. Automatically search for one `.sln`
4. Automatically search for one `.csproj`

If multiple solutions or projects are found during auto-discovery, the action fails and asks you to specify the target explicitly.

---

# Examples

## Build a Solution

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

  with:
    solution-path: src/MySolution.sln
```

---

## Build a Project

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

  with:
    project-path: src/Api/Api.csproj
```

---

## Release Build

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

  with:
    solution-path: MySolution.sln
    configuration: Release
```

---

## Debug Build

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

  with:
    project-path: src/App/App.csproj
    configuration: Debug
```

---

## Custom MSBuild Properties

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

  with:
    project-path: src/Api/Api.csproj

    properties: |
      Version=1.2.0
      ContinuousIntegrationBuild=true
      TreatWarningsAsErrors=true
```

---

## Additional Arguments

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

  with:
    project-path: src/Api/Api.csproj

    arguments: |
      --no-incremental
```

---

## Working Directory

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

  with:
    working-directory: backend
    solution-path: MySolution.sln
```

---

# Example CI Pipeline

```yaml
name: Build

on:
  push:

jobs:

  build:

    runs-on: ubuntu-latest

    steps:

      - uses: actions/checkout@v4

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/setup-dotnet@v1

        with:
          dotnet-version: 10.0.x

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
```

---

# Notes

- This action always executes `dotnet build --no-restore`.
- Run a restore action before using this action.
- Release is the default configuration because it is optimized for CI and production builds.
- Project path has higher priority than solution path.

---

# Best Practices

✔ Restore dependencies before build.

✔ Run tests after build.

✔ Upload build artifacts after build.

✔ Publish using a dedicated publish action.

✔ Keep each action responsible for one task.

---

# License

MIT License.


## Prerequisites

This action expects dependencies to be restored before execution.

Use the DotNet Restore action first:

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1
```

The build command always runs with:

```text
dotnet build --no-restore
```
