# Setup .NET Environment

Prepare a .NET environment for CI workflows.

## Inputs

<h2>Inputs</h2>

<table>
  <tr>
    <th width="30%">Input</th>
    <th width="10%">Required</th>
    <th width="20%">Default</th>
    <th>Description</th>
  </tr>

  <tr>
    <td><code>dotnet-version</code></td>
    <td align="center">✅</td>
    <td align="center">—</td>
    <td>.NET SDK version to install.</td>
  </tr>

  <tr>
    <td><code>cache</code></td>
    <td align="center">❌</td>
    <td><code>true</code></td>
    <td>Enable NuGet package caching.</td>
  </tr>

  <tr>
    <td><code>cache-dependency-path</code></td>
    <td align="center">❌</td>
    <td><code>**/*.csproj</code></td>
    <td>Dependency files used to generate the cache key.</td>
  </tr>
</table>

---

## Example

```yaml
- uses: mohamedtalat2003/MT-Kit-Actions/actions/setup-dotnet@v1
  with:
    dotnet-version: '9.0.x'
    cache: true
    cache-dependency-path: '**/*.csproj'
```
