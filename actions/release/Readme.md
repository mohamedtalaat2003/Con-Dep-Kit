# Release

Create a GitHub Release for a version tag (for example `v1.2.0`) with auto-generated release notes, and optionally attach .NET publish output or other files.

This action uses the GitHub CLI (`gh`), which is preinstalled on GitHub-hosted runners. It validates the inputs, archives any directories you list, and creates the release for the tag that triggered the workflow.

---

# Features

- Creates a release for the current tag, or for a tag you pass in.
- Generates release notes from merged pull requests and commits.
- Attaches files, directories and glob patterns. Directories are archived as `zip` or `tar.gz`.
- Supports pre-releases and drafts.
- Refuses to create a release for a tag that does not exist on the remote.
- On a re-run, uploads the assets to the existing release instead of failing.
- Exposes the release URL and tag as outputs.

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
      <td><code>tag</code></td>
      <td>Tag to release. Required when the workflow was not triggered by a tag push.</td>
      <td>❌</td>
      <td>The triggering tag</td>
    </tr>
    <tr>
      <td><code>name</code></td>
      <td>Release title.</td>
      <td>❌</td>
      <td>The tag</td>
    </tr>
    <tr>
      <td><code>path</code></td>
      <td>Files, directories or glob patterns to attach, one per line. Directories are archived as <code>&lt;directory&gt;-&lt;tag&gt;.&lt;format&gt;</code>.</td>
      <td>❌</td>
      <td><code>Empty</code></td>
    </tr>
    <tr>
      <td><code>archive-format</code></td>
      <td>Archive format for directories: <code>zip</code> or <code>tar.gz</code>.</td>
      <td>❌</td>
      <td><code>zip</code></td>
    </tr>
    <tr>
      <td><code>body</code></td>
      <td>Text shown above the generated release notes. Supports Markdown and multi-line text.</td>
      <td>❌</td>
      <td><code>Empty</code></td>
    </tr>
    <tr>
      <td><code>generate-notes</code></td>
      <td>Generate release notes from merged pull requests and commits.</td>
      <td>❌</td>
      <td><code>true</code></td>
    </tr>
    <tr>
      <td><code>prerelease</code></td>
      <td>Mark the release as a pre-release.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
    <tr>
      <td><code>draft</code></td>
      <td>Create the release as a draft.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
    <tr>
      <td><code>token</code></td>
      <td>GitHub token with <code>contents: write</code> permission.</td>
      <td>❌</td>
      <td><code>${{ github.token }}</code></td>
    </tr>
  </tbody>
</table>

---

<h2>Outputs</h2>

<table>
  <thead>
    <tr>
      <th>Name</th>
      <th>Description</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>url</code></td>
      <td>URL of the release.</td>
    </tr>
    <tr>
      <td><code>tag</code></td>
      <td>Tag of the release.</td>
    </tr>
  </tbody>
</table>

---

# Examples

## Release on Every Version Tag

The job needs `contents: write` so the default token can create releases.

```yaml
name: Release
on:
  push:
    tags: ['v*']

permissions:
  contents: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/setup-dotnet@v1

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/restore@v1

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/build@v1

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/publish@v1
        with:
          output: artifacts/publish

      - uses: mohamedtalaat2003/Con-Dep-Kit/actions/release@v1
        with:
          path: artifacts/publish
```

This creates the release `v1.2.0` with generated notes and attaches `publish-v1.2.0.zip`.

---

## Pre-release for Tags Like `v2.0.0-rc.1`

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/release@v1
  with:
    path: artifacts/publish
    prerelease: ${{ contains(github.ref_name, '-') }}
```

---

## Draft Release with Several Assets

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/release@v1
  with:
    draft: true
    archive-format: tar.gz
    path: |
      artifacts/publish
      artifacts/packages/*.nupkg
      CHANGELOG.md
```

---

## Custom Title and Notes

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/release@v1
  with:
    name: My App ${{ github.ref_name }}
    body: |
      Download the archive for your platform below.
```

---

## Use the Release URL

```yaml
- name: Release
  id: release
  uses: mohamedtalaat2003/Con-Dep-Kit/actions/release@v1

- run: echo "Released ${{ steps.release.outputs.tag }} at ${{ steps.release.outputs.url }}"
```

---

# Validation

Before creating the release, this action verifies that:

- A tag is available, either from the `tag` input or from the tag push that triggered the workflow.
- `token` is provided.
- `generate-notes`, `prerelease` and `draft` are either `true` or `false`.
- `archive-format` is `zip` or `tar.gz`.
- Every line in `path` matches at least one file or directory.
- Required tools (`gh`, and `zip` for zip archives) are available.

If validation fails, the workflow stops with a clear error message.

Example:

```text
::error::No files match 'artifacts/packages/*.nupkg'.
```

---

# Notes

- The tag must already exist on the remote. Push the tag first (`git push origin v1.2.0`), then let the workflow run on it.
- If a release for the tag already exists (for example when re-running a workflow), the assets are uploaded to it and files with the same name are replaced. Its title, notes and flags are left as they are.
- Patterns support `*`, `?` and `**`.
- Releases created with the default `GITHUB_TOKEN` do not trigger other workflows. Use a personal access token in `token` if you need that.

---

# License

This project is licensed under the MIT License.
