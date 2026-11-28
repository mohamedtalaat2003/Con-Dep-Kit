# DotNet Restore
 
Restore NuGet dependencies for .NET projects or solutions in GitHub Actions.

This action restores all required NuGet packages before building, testing, or publishing your application.

---

## Features

- ✅ Restore a solution (`*.sln`)
- ✅ Restore a project (`*.csproj`)
- ✅ Automatic target discovery
- ✅ Supports monorepos
- ✅ Reusable in any CI/CD workflow
- ✅ Designed to work with the other actions in the DotNet Toolkit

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
      <td>Path or glob pattern to project file(s). <strong>Project path takes higher priority than solution path.</strong></td>
      <td>❌</td>
      <td><code>Auto Detect</code></td>
    </tr>
    <tr>
      <td><code>working-directory</code></td>
      <td>Working directory where the restore command will run.</td>
      <td>❌</td>
      <td><code>.</code></td>
    </tr>
    <tr>
      <td><code>properties</code></td>
      <td>Additional MSBuild properties (<code>Key=Value</code>).</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>arguments</code></td>
      <td>Additional arguments passed to <code>dotnet restore</code>.</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
  </tbody>
</table>
---

# How Target Resolution Works

The action resolves the restore target in the following order:

1. `project-path`
2. `solution-path`
3. Automatically search for a single `.sln`
4. Automatically search for a single `.csproj`

If multiple projects or solutions are found during auto-discovery, the action fails and asks you to specify the target explicitly.

---

# Examples

## Restore a Solution

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1

  with:
    solution-path: src/MySolution.sln
```

---

## Restore a Project

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1

  with:
    project-path: src/Api/Api.csproj
```

---

## Automatic Discovery

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1
```

If there is exactly one solution or project, it will be restored automatically.

---

## Monorepo

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1

  with:
    project-path: src/Services/**/Api.csproj
```

---

# Example Workflow

```yaml
name: Restore

on:
  push:

jobs:

  restore:

    runs-on: ubuntu-latest

    steps:

      - uses: actions/checkout@v4

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/setup-dotnet@v1

        with:
          dotnet-version: 10.0.x

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1

        with:
          solution-path: MySolution.sln
```

---

# Best Practices

✔ Run this action before **Build**, **Test**, or **Publish**.

✔ Restore dependencies only once during the workflow.

✔ Combine with NuGet package caching for faster builds.

✔ Keep restore isolated from build to improve logging, troubleshooting, and maintainability.

---

# Notes

- Project path has higher priority than solution path.
- This action only executes `dotnet restore`.
- No build or compilation is performed.
- No tests are executed.
- If no target is specified, the action attempts automatic discovery.

---

# Recommended Pipeline

```text
Checkout
    │
    ▼
Setup .NET
    │
    ▼
Restore
    │
    ▼
Build
    │
    ▼
Test
    │
    ▼
Publish
```

---

# License

MIT License.
