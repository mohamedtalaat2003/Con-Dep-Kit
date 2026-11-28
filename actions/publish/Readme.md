# DotNet Publish

Publish .NET applications using `dotnet publish` with support for multiple deployment strategies.

This action is designed for CI/CD workflows and focuses only on producing deployment-ready artifacts. It does **not** perform deployment to Azure, AWS, Docker, or any hosting provider.

## Part of

This action is part of the **.NET CI/CD Toolkit**, a collection of reusable GitHub Composite Actions for building modern .NET pipelines.
---

# Features

- Publish projects or solutions.
- Project has higher priority than Solution.
- Automatic project/solution discovery.
- Framework-Dependent deployment.
- Self-Contained deployment.
- Single-File deployment.
- ReadyToRun compilation.
- Native AOT compilation.
- Custom Runtime Identifier (RID).
- Custom Target Framework (TFM).
- Custom output directory.
- Additional MSBuild properties.
- Additional command-line arguments.
- Designed for deployment pipelines.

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
      <td>Path or glob pattern to the solution (<code>.sln</code>).</td>
      <td>❌</td>
      <td><code>Auto Detect</code></td>
    </tr>
    <tr>
      <td><code>project-path</code></td>
      <td>Path or glob pattern to the project (<code>.csproj</code>). <strong>Project path takes higher priority than solution path.</strong></td>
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
      <td><code>output</code></td>
      <td>Directory where published files will be generated.</td>
      <td>❌</td>
      <td><code>artifacts/publish</code></td>
    </tr>
    <tr>
      <td><code>runtime</code></td>
      <td>Runtime Identifier (RID), such as <code>linux-x64</code> or <code>win-x64</code>. Required for <strong>Self-Contained</strong> and <strong>Native AOT</strong> deployments.</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>self-contained</code></td>
      <td>Publish a self-contained application that includes the .NET runtime.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
    <tr>
      <td><code>publish-single-file</code></td>
      <td>Bundle the application into a single executable.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
    <tr>
      <td><code>publish-ready-to-run</code></td>
      <td>Compile assemblies ahead of time (ReadyToRun) to improve startup performance.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
    <tr>
      <td><code>publish-aot</code></td>
      <td>Publish the application using Native AOT compilation.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
    <tr>
      <td><code>use-apphost</code></td>
      <td>Generate a native executable for framework-dependent deployments.</td>
      <td>❌</td>
      <td><code>true</code></td>
    </tr>
    <tr>
      <td><code>framework</code></td>
      <td>Target Framework Moniker (TFM), for example <code>net8.0</code>.</td>
      <td>❌</td>
      <td><code>Current project framework</code></td>
    </tr>
    <tr>
      <td><code>properties</code></td>
      <td>Additional MSBuild properties. Specify one property per line using <code>Key=Value</code>.</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>arguments</code></td>
      <td>Additional arguments passed directly to <code>dotnet publish</code>.</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>working-directory</code></td>
      <td>Working directory where the publish command will execute.</td>
      <td>❌</td>
      <td><code>.</code> (Repository Root)</td>
    </tr>
  </tbody>
</table>

---

# Examples

## Framework-Dependent Deployment

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    project-path: src/WebApi/WebApi.csproj
```

---

## Framework-Dependent with AppHost

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    project-path: src/WebApi/WebApi.csproj
    use-apphost: true
```

---

## Self-Contained Deployment

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    project-path: src/WebApi/WebApi.csproj
    self-contained: true
    runtime: linux-x64
```

---

## Single File Deployment

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    project-path: src/WebApi/WebApi.csproj
    self-contained: true
    runtime: linux-x64
    publish-single-file: true
```

---

## ReadyToRun Deployment

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    project-path: src/WebApi/WebApi.csproj
    publish-ready-to-run: true
```

---

## Native AOT Deployment

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    project-path: src/WebApi/WebApi.csproj
    publish-aot: true
    runtime: linux-x64
```

---

## Custom Output Directory

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    output: artifacts/release
```

---

## Target Framework

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    framework: net9.0
```

---

## Additional MSBuild Properties

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    properties: |
      Version=1.0.0
      ContinuousIntegrationBuild=true
```

---

## Additional Arguments

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
  with:
    arguments: --disable-build-servers
```

---

# Project Resolution

The action resolves the publish target in the following order:

1. `project-path`
2. `solution-path`
3. Automatically detect a single `.sln`
4. Automatically detect a single `.csproj`

If multiple projects or solutions are found during auto-detection, the action fails and asks you to specify the target explicitly.

---

# Deployment Strategies

## Framework-Dependent

Publishes the application without including the .NET runtime.

The target machine must already have the required .NET Runtime installed.

Recommended for:

- Azure App Service
- IIS
- Linux servers with .NET installed
- Most production environments

---

## Self-Contained

Publishes the application together with the .NET runtime.

No runtime installation is required on the target machine.

Requires a Runtime Identifier (RID).

---

## Single File

Bundles the published application into a single executable.

Useful for simple deployments and distribution.

Can be combined with Self-Contained deployment.

---

## ReadyToRun

Precompiles assemblies during publishing to improve startup performance.

Useful for production applications with faster startup requirements.

---

## Native AOT

Compiles the application directly to native machine code.

Benefits:

- Very fast startup
- Lower memory usage
- No JIT compilation

Requires a Runtime Identifier (RID).

---

# Notes

- This action executes `dotnet publish --no-build`.
- The project should already be restored, built, and tested.
- Published files are written to the configured output directory.
- Additional CLI arguments are appended to the generated `dotnet publish` command.
- This action only generates publish artifacts. Deployment to Azure, AWS, Docker, or any hosting platform should be handled by separate actions.

---

# License

Licensed under the MIT License.
