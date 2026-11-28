# Download Artifact

Download artifacts previously uploaded during a GitHub Actions workflow.

This action is a lightweight wrapper around `actions/download-artifact` that validates the download directory before retrieving artifacts.

---

# Features

- Download a specific artifact.
- Download all available artifacts.
- Merge multiple artifacts into a single directory.
- Automatically create the download directory.
- Validate the destination path before downloading.
- Simple integration with CI/CD pipelines.

---

# Inputs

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
      <td>Name of the artifact to download. Leave empty to download all artifacts.</td>
      <td>❌</td>
      <td>All artifacts</td>
    </tr>
    <tr>
      <td><code>path</code></td>
      <td>Destination directory where artifacts will be downloaded.</td>
      <td>❌</td>
      <td><code>artifacts</code></td>
    </tr>
    <tr>
      <td><code>merge-multiple</code></td>
      <td>Merge multiple downloaded artifacts into a single directory.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
  </tbody>
</table>

---

# Examples

## Download a Specific Artifact

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/download-artifact@v1
  with:
    name: publish
```

---

## Download to a Custom Directory

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/download-artifact@v1
  with:
    name: publish
    path: deploy
```

---

## Download All Artifacts

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/download-artifact@v1
```

---

## Merge Multiple Artifacts

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/download-artifact@v1
  with:
    path: artifacts
    merge-multiple: true
```

---

# Validation

Before downloading, this action verifies that:

- The destination path is not empty.
- The destination directory exists (or creates it automatically if necessary).

If validation fails, the workflow stops with a clear error message.

Example:

```text
::error::Download path cannot be empty.
```

---

# Notes

- This action is built on top of `actions/download-artifact`.
- If `name` is omitted, all available artifacts are downloaded.
- The destination directory is created automatically if it does not exist.
- Downloaded artifacts can be used by deployment, packaging, or release steps later in the workflow.

---

# Typical CI/CD Flow

```text
Build
    │
    ▼
Publish
    │
    ▼
Upload Artifact
═══════════════════════
Deploy
    │
    ▼
Download Artifact
    │
    ▼
Deploy Application
```

---

# License

This project is licensed under the MIT License.
