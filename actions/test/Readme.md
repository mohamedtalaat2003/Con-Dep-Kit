# DotNet Test
 
Execute .NET tests for projects or solutions using `dotnet test`.

This action supports:

- ✅ Project or Solution testing
- ✅ Automatic project/solution discovery
- ✅ TRX logger
- ✅ Code Coverage collection
- ✅ MSBuild properties
- ✅ Test filtering
- ✅ Additional command-line arguments

---

# Features

- Execute tests for a project or an entire solution.
- Project has higher priority than Solution.
- Automatically discovers a single solution or project if no path is provided.
- Generates TRX test reports.
- Supports XPlat Code Coverage.
- Supports additional MSBuild properties.
- Supports custom CLI arguments.
- Stops immediately if any test execution fails.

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
      <td>Path or glob pattern to the solution file (<code>.sln</code>).</td>
      <td>❌</td>
      <td><code>Auto Detect</code></td>
    </tr>
    <tr>
      <td><code>project-path</code></td>
      <td>Path or glob pattern to the test project (<code>.csproj</code>). <strong>Project path takes higher priority than solution path.</strong></td>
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
      <td><code>logger</code></td>
      <td>Test logger format.</td>
      <td>❌</td>
      <td><code>trx</code></td>
    </tr>
    <tr>
      <td><code>logger-path</code></td>
      <td>Directory where logger output files will be stored.</td>
      <td>❌</td>
      <td><code>TestResults/Logger</code></td>
    </tr>
    <tr>
      <td><code>collect</code></td>
      <td>Data collector (for example <code>XPlat Code Coverage</code>).</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>collect-path</code></td>
      <td>Directory where collector output files will be stored.</td>
      <td>❌</td>
      <td><code>TestResults/Coverage</code></td>
    </tr>
    <tr>
      <td><code>filter</code></td>
      <td>Run only tests matching the specified filter.</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>properties</code></td>
      <td>Additional MSBuild properties. Specify one property per line using <code>Key=Value</code>.</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>arguments</code></td>
      <td>Additional arguments passed directly to <code>dotnet test</code>.</td>
      <td>❌</td>
      <td><code>None</code></td>
    </tr>
    <tr>
      <td><code>working-directory</code></td>
      <td>Working directory where the command will run.</td>
      <td>❌</td>
      <td><code>.</code> (Repository Root)</td>
    </tr>
  </tbody>
</table>

---

# Examples

## Test a Solution

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
  with:
    solution-path: MySolution.sln
```

---

## Test a Project

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
  with:
    project-path: tests/Api.Tests/Api.Tests.csproj
```

---

## Generate TRX Report

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
  with:
    project-path: tests/Api.Tests/Api.Tests.csproj
    logger: trx
    logger-path: TestResults/Logger
```

---

## Collect Code Coverage

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
  with:
    project-path: tests/Api.Tests/Api.Tests.csproj
    collect: "XPlat Code Coverage"
    collect-path: TestResults/Coverage
```

---

## Filter Tests

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
  with:
    solution-path: MySolution.sln
    filter: Category=Integration
```

---

## Pass Additional MSBuild Properties

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
  with:
    project-path: tests/Api.Tests/Api.Tests.csproj
    properties: |
      ContinuousIntegrationBuild=true
      TreatWarningsAsErrors=true
```

---

## Pass Additional Arguments

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/test@v1
  with:
    project-path: tests/Api.Tests/Api.Tests.csproj
    arguments: --blame-hang-timeout 5m
```

---

# Project Resolution

The action resolves test targets in the following order:

1. `project-path`
2. `solution-path`
3. Automatically detect a single `.sln`
4. Automatically detect a single `.csproj`

If multiple projects or solutions are found during auto-detection, the action fails and asks you to specify the target explicitly.

---

# Notes

- Tests are executed using `dotnet test --no-build`.
- The action assumes the project has already been restored and built.
- Logger output and code coverage are stored in separate directories.
- Any additional CLI arguments are appended to the generated `dotnet test` command.

---

# License

This project is licensed under the MIT License.
