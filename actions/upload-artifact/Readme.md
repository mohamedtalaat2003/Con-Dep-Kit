# Upload Artifact

Upload files or directories as GitHub Actions artifacts.

This action is a lightweight wrapper around `actions/upload-artifact` that validates the artifact path before uploading, providing clearer error messages when the specified file or directory does not exist.

---

# Features

- Upload files or directories as GitHub Actions artifacts.
- Validate that the artifact path exists before uploading.
- Supports artifact retention configuration.
- Supports configurable compression level.
- Supports overwriting existing artifacts.
- Supports uploading hidden files.
- Simple integration with CI/CD pipelines.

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
      <td><code>name</code></td>
      <td>Name of the uploaded artifact.</td>
      <td>❌</td>
      <td><code>publish</code></td>
    </tr>
    <tr>
      <td><code>path</code></td>
      <td>File or directory to upload as an artifact.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>retention-days</code></td>
      <td>Number of days to retain the artifact before automatic deletion.</td>
      <td>❌</td>
      <td><code>90</code></td>
    </tr>
    <tr>
      <td><code>compression-level</code></td>
      <td>Compression level from <code>0</code> (no compression) to <code>9</code> (maximum compression).</td>
      <td>❌</td>
      <td><code>6</code></td>
    </tr>
    <tr>
      <td><code>overwrite</code></td>
      <td>Replace an existing artifact with the same name if it already exists.</td>
      <td>❌</td>
      <td><code>true</code></td>
    </tr>
    <tr>
      <td><code>include-hidden-files</code></td>
      <td>Include hidden files and directories in the uploaded artifact.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
  </tbody>
</table>

---

# Examples

## Upload Publish Output

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/upload-artifact@v1
  with:
    name: publish
    path: artifacts/publish
```

---

## Upload Build Output

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/upload-artifact@v1
  with:
    name: build
    path: artifacts/build
```

---

## Upload Test Results

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/upload-artifact@v1
  with:
    name: test-results
    path: TestResults
```

---

## Keep Artifact for 7 Days

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/upload-artifact@v1
  with:
    name: publish
    path: artifacts/publish
    retention-days: 7
```

---

## Disable Compression

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/upload-artifact@v1
  with:
    name: publish
    path: artifacts/publish
    compression-level: 0
```

---

## Upload Hidden Files

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/upload-artifact@v1
  with:
    name: publish
    path: artifacts/publish
    include-hidden-files: true
```

---

# Validation

Before uploading, this action verifies that:

- The provided `path` is not empty.
- The specified file or directory exists.

If validation fails, the workflow stops with a clear error message instead of invoking the upload action.

Example:

```text
::error::Artifact path 'artifacts/publish' does not exist.
```

---

# Notes

- This action is built on top of `actions/upload-artifact`.
- Only existing files and directories can be uploaded.
- Validation is performed before starting the upload process.
- Artifacts can be downloaded later in another job or workflow using `actions/download-artifact`.

---

# License

This project is licensed under the MIT License.
