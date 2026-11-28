# Docker Build

Build a Docker image from a Dockerfile using Docker Buildx.

This action validates the Docker build environment, constructs the build command, and generates a Docker image ready for local use or for a later push step.

---

# Features

- Build Docker images using Docker Buildx.
- Supports custom Dockerfile locations.
- Supports multi-stage Docker builds.
- Supports multi-platform builds.
- Supports build arguments.
- Supports disabling Docker cache.
- Validates all required inputs before building.
- Exports image information for later workflow steps.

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
      <td><code>context</code></td>
      <td>Build context directory.</td>
      <td>❌</td>
      <td><code>.</code></td>
    </tr>
    <tr>
      <td><code>dockerfile</code></td>
      <td>Path to the Dockerfile (auto-detected if omitted).</td>
      <td>❌</td>
      <td><code>Auto Detect</code></td>
    </tr>
    <tr>
      <td><code>image</code></td>
      <td>Docker image name (defaults to lowercase repository name if omitted).</td>
      <td>❌</td>
      <td><code>Repository Name</code></td>
    </tr>
    <tr>
      <td><code>tag</code></td>
      <td>Docker image tag.</td>
      <td>❌</td>
      <td><code>latest</code></td>
    </tr>
    <tr>
      <td><code>target</code></td>
      <td>Target stage for multi-stage Docker builds.</td>
      <td>❌</td>
      <td><code>Empty</code></td>
    </tr>
    <tr>
      <td><code>platform</code></td>
      <td>Target platform (for example <code>linux/amd64</code>).</td>
      <td>❌</td>
      <td><code>Empty</code></td>
    </tr>
    <tr>
      <td><code>build-args</code></td>
      <td>Additional Docker build arguments (<code>KEY=VALUE</code>). Supports multiple lines.</td>
      <td>❌</td>
      <td><code>Empty</code></td>
    </tr>
    <tr>
      <td><code>no-cache</code></td>
      <td>Disable the Docker build cache.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
  </tbody>
</table>
---

# Outputs

| Name | Description |
|------|-------------|
| `image` | Docker image name. |
| `tag` | Docker image tag. |
| `image-ref` | Full image reference (`image:tag`). |

---

# Examples

## Basic Build

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/docker-build@v1
  with:
    image: myapp
```

---

## Build With Custom Tag

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/docker-build@v1
  with:
    image: myapp
    tag: v1.0.0
```

---

## Build From Custom Dockerfile

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/docker-build@v1
  with:
    image: myapp
    dockerfile: src/Web/Dockerfile
    context: .
```

---

## Multi-stage Build

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/docker-build@v1
  with:
    image: myapp
    target: production
```

---

## Multi-platform Build

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/docker-build@v1
  with:
    image: myapp
    platform: linux/amd64
```

---

## Build With Build Arguments

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/docker-build@v1
  with:
    image: myapp

    build-args: |
      VERSION=1.0.0
      BUILD_NUMBER=100
```

---

## Disable Docker Cache

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/docker-build@v1
  with:
    image: myapp
    no-cache: true
```

---

# Validation

Before building, this action verifies that:

- The build context exists.
- The Dockerfile exists.
- The image name is provided.
- The image tag is provided.
- `no-cache` is either `true` or `false`.
- Every build argument follows the `KEY=VALUE` format.
- Docker is installed.
- Docker Buildx is available.

If validation fails, the workflow stops immediately with a clear error message.

Example:

```text
::error::Dockerfile 'Dockerfile' does not exist.
```

---

# Build Flow

```text
Validate Inputs
        │
        ▼
Verify Docker Environment
        │
        ▼
Construct Build Command
        │
        ▼
Build Docker Image
        │
        ▼
Verify Image
        │
        ▼
Export Outputs
```

---

# Notes

- This action builds the Docker image locally.
- The generated image is loaded into the local Docker daemon using `--load`.
- This action does **not** push images to a registry.
- To publish the image, use the **Docker Push** action after this step.

---

# Typical Workflow

```text
Publish
      │
      ▼
Docker Build
      │
      ▼
Docker Push
      │
      ▼
Deploy Container
```

---

# License

This project is licensed under the MIT License.
