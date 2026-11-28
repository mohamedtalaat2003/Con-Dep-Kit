# Deploy SSH

Deploy published application files to a remote Linux server over SSH and optionally execute post-deployment commands.

This action provides a secure deployment workflow by validating all required inputs, preparing an SSH environment, transferring files using `rsync`, and executing deployment commands on the target server.

---

# Features

- Deploy files securely over SSH.
- Supports both files and directories.
- Automatically creates the destination directory.
- Optional cleanup of the target directory before deployment.
- Execute custom commands after deployment.
- Validates required inputs before deployment.
- Automatically removes temporary SSH credentials.
- Uses `rsync` for efficient file synchronization.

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
      <td><code>host</code></td>
      <td>Remote server IP address or domain name.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>port</code></td>
      <td>SSH port.</td>
      <td>❌</td>
      <td><code>22</code></td>
    </tr>
    <tr>
      <td><code>username</code></td>
      <td>SSH username.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>private-key</code></td>
      <td>SSH private key content stored in GitHub Secrets.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>source</code></td>
      <td>Local file or directory to deploy.</td>
      <td>❌</td>
      <td><code>.</code></td>
    </tr>
    <tr>
      <td><code>target</code></td>
      <td>Destination directory on the remote server.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>clean-target</code></td>
      <td>Remove existing files from the target directory before deployment.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
    <tr>
      <td><code>post-deploy-commands</code></td>
      <td>Commands to execute on the remote server after deployment. Supports multi-line commands.</td>
      <td>❌</td>
      <td><code>Empty</code></td>
    </tr>
  </tbody>
</table>

---

# Examples

## Basic Deployment

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/deploy@v1
  with:
    host: ${{ secrets.SERVER_HOST }}
    username: ubuntu
    private-key: ${{ secrets.SSH_PRIVATE_KEY }}
    source: artifacts/publish
    target: /var/www/myapp
```

---

## Deployment with Target Cleanup

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/deploy@v1
  with:
    host: ${{ secrets.SERVER_HOST }}
    username: ubuntu
    private-key: ${{ secrets.SSH_PRIVATE_KEY }}
    source: artifacts/publish
    target: /var/www/myapp
    clean-target: true
```

---

## Deployment with Post-Deployment Commands

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/deploy@v1
  with:
    host: ${{ secrets.SERVER_HOST }}
    username: ubuntu
    private-key: ${{ secrets.SSH_PRIVATE_KEY }}
    source: artifacts/publish
    target: /var/www/myapp

    post-deploy-commands: |
      sudo systemctl restart myapp
      sudo systemctl status myapp --no-pager
```

---

## Deploy on a Custom SSH Port

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/deploy@v1
  with:
    host: ${{ secrets.SERVER_HOST }}
    port: 2222
    username: deploy
    private-key: ${{ secrets.SSH_PRIVATE_KEY }}
    source: artifacts/publish
    target: /opt/myapp
```

---

# Validation

Before deployment, this action verifies that:

- Host is provided.
- Username is provided.
- SSH private key is provided.
- Source path exists.
- Target path is provided.
- SSH port is valid.
- `clean-target` is either `true` or `false`.
- The root directory (`/`) cannot be cleaned.
- Required tools (`ssh` and `rsync`) are available.

If validation fails, the workflow stops with a clear error message.

Example:

```text
::error::Source 'artifacts/publish' does not exist.
```

---

# Deployment Flow

```text
Validate Inputs
        │
        ▼
Prepare SSH Environment
        │
        ▼
(Optional) Clean Target Directory
        │
        ▼
Transfer Files (rsync)
        │
        ▼
Execute Post-Deployment Commands
        │
        ▼
Deployment Completed
```

---

# Security

This action follows several security best practices:

- Uses SSH key authentication instead of passwords.
- Stores the private key in a temporary file with restricted permissions (`600`).
- Automatically removes temporary files after execution.
- Verifies the remote host before establishing the SSH connection.
- Prevents accidental cleanup of the root (`/`) directory.

---

# Notes

- `rsync` must be available on both the GitHub Actions runner and the target server.
- The destination directory is created automatically if it does not exist.
- When `clean-target` is set to `true`, old files that are no longer part of the deployment are removed before copying the new files.
- Post-deployment commands are executed only after a successful file transfer.

---

# Typical CI/CD Flow

```text
Setup .NET
      │
Restore
      │
Build
      │
Test
      │
Publish
      │
Upload Artifact
═══════════════════════════════
Download Artifact
      │
Deploy SSH
      │
Application Running
```

---

# License

This project is licensed under the MIT License.
