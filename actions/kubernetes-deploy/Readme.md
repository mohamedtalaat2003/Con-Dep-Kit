# Kubernetes Deploy

Deploy Kubernetes resources using `kubectl`.

This action authenticates with a Kubernetes cluster using a kubeconfig file, applies Kubernetes manifests, automatically discovers Deployments, and optionally waits until all deployments complete successfully.

---

# Features

- Deploy Kubernetes resources using `kubectl apply`.
- Supports both a single manifest file and a directory of manifests.
- Automatically discovers Deployments after applying resources.
- Waits for Deployment rollout completion.
- Supports custom Kubernetes namespaces.
- Supports selecting a Kubernetes context.
- Uses a temporary kubeconfig file for improved security.
- Cleans up temporary credentials after execution.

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
      <td><code>kubeconfig</code></td>
      <td>Kubernetes kubeconfig file content. Store it as a GitHub Secret.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>manifests</code></td>
      <td>Path to a Kubernetes manifest file or directory (auto-detected from <code>k8s/</code>, <code>kubernetes/</code>, <code>manifests/</code>, <code>deploy/</code> if omitted).</td>
      <td>❌</td>
      <td><code>Auto Detect</code></td>
    </tr>
    <tr>
      <td><code>namespace</code></td>
      <td>Kubernetes namespace.</td>
      <td>❌</td>
      <td><code>default</code></td>
    </tr>
    <tr>
      <td><code>context</code></td>
      <td>Kubernetes context to use. If empty, the current context is used.</td>
      <td>❌</td>
      <td>Empty</td>
    </tr>
    <tr>
      <td><code>wait</code></td>
      <td>Wait until all discovered Deployments finish rolling out.</td>
      <td>❌</td>
      <td><code>true</code></td>
    </tr>
    <tr>
      <td><code>timeout</code></td>
      <td>Maximum rollout waiting time.</td>
      <td>❌</td>
      <td><code>300s</code></td>
    </tr>
  </tbody>
</table>
---

# Examples

## Deploy a Manifest

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/kubernetes-deploy@v1
  with:
    kubeconfig: ${{ secrets.KUBECONFIG }}
    manifests: k8s/deployment.yaml
```

---

## Deploy a Directory

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/kubernetes-deploy@v1
  with:
    kubeconfig: ${{ secrets.KUBECONFIG }}
    manifests: k8s/
```

---

## Deploy to a Custom Namespace

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/kubernetes-deploy@v1
  with:
    kubeconfig: ${{ secrets.KUBECONFIG }}
    manifests: k8s/
    namespace: production
```

---

## Deploy Using a Specific Context

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/kubernetes-deploy@v1
  with:
    kubeconfig: ${{ secrets.KUBECONFIG }}
    manifests: k8s/
    context: production-cluster
```

---

## Disable Rollout Waiting

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/kubernetes-deploy@v1
  with:
    kubeconfig: ${{ secrets.KUBECONFIG }}
    manifests: k8s/
    wait: false
```

---

## Custom Rollout Timeout

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/kubernetes-deploy@v1
  with:
    kubeconfig: ${{ secrets.KUBECONFIG }}
    manifests: k8s/
    timeout: 600s
```

---

# Validation

Before deploying, this action verifies that:

- `kubectl` is installed.
- A kubeconfig is provided.
- The manifest path exists.
- The `wait` input is either `true` or `false`.
- The requested Kubernetes context exists (when specified).

If validation fails, the workflow stops immediately with a clear error message.

Example:

```text
::error::Manifest path 'k8s/' does not exist.
```

---

# Deployment Flow

```text
Validate Inputs
        │
        ▼
Verify kubectl
        │
        ▼
Create Temporary kubeconfig
        │
        ▼
Select Context
        │
        ▼
Apply Kubernetes Resources
        │
        ▼
Discover Deployments
        │
        ▼
Wait for Rollout (Optional)
        │
        ▼
Cleanup Temporary kubeconfig
```

---

# Security

This action follows Kubernetes deployment best practices:

- Uses a temporary kubeconfig file.
- Removes the kubeconfig automatically after execution.
- Never stores cluster credentials in the repository.
- Supports GitHub Secrets for secure authentication.

---

# Notes

- Requires `kubectl` to be installed on the runner.
- Supports any Kubernetes cluster accessible through a valid kubeconfig.
- Automatically detects all Deployment resources contained in the provided manifests.
- When `wait` is enabled, the action waits until every discovered Deployment completes successfully.

---

# Typical Workflow

```text
Docker Build
      │
      ▼
Docker Push
      │
      ▼
Kubernetes Deploy
```

Or for applications deployed without Docker image creation during the same workflow:

```text
Build Image
      │
      ▼
Push Image
      │
      ▼
Kubernetes Deploy
```

---

# License

This project is licensed under the MIT License.
