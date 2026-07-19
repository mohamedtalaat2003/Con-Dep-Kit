# Docker Push

Push a Docker image to a container registry.

This action authenticates with a container registry, validates the requested image, and pushes it to the configured registry.

---

# Features

- Push Docker images to any OCI-compatible registry.
- Secure authentication using `docker login --password-stdin`.
- Supports Docker Hub and private registries.
- Automatically retags images when required.
- Validates all required inputs.
- Verifies that the Docker image exists before pushing.
- Logs out from the registry after completion.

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
      <td><code>registry</code></td>
      <td>Container registry URL.</td>
      <td>❌</td>
      <td><code>docker.io</code></td>
    </tr>
    <tr>
      <td><code>username</code></td>
      <td>Container registry username.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>password</code></td>
      <td>Container registry password or access token.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>image</code></td>
      <td>Docker image name.
      For private registries, provide the image name in the format expected by the target registry (for example my-org/myapp when required).</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>tag</code></td>
      <td>Docker image tag.</td>
      <td>❌</td>
      <td><code>latest</code></td>
    </tr>
  </tbody>
</table>

---

# Examples

## Push to Docker Hub

```yaml
- uses: your-org/docker-push@v1
  with:
    username: ${{ secrets.DOCKER_USERNAME }}
    password: ${{ secrets.DOCKER_PASSWORD }}
    image: myapp
```

---

## Push a Specific Tag

```yaml
- uses: your-org/docker-push@v1
  with:
    username: ${{ secrets.DOCKER_USERNAME }}
    password: ${{ secrets.DOCKER_PASSWORD }}
    image: myapp
    tag: v1.0.0
```

---

## Push to GitHub Container Registry

```yaml
- uses: your-org/docker-push@v1
  with:
    registry: ghcr.io
    username: ${{ github.actor }}
    password: ${{ secrets.GITHUB_TOKEN }}
    image: my-org/myapp
    tag: latest
```

---

## Push to Azure Container Registry

```yaml
- uses: your-org/docker-push@v1
  with:
    registry: myregistry.azurecr.io
    username: ${{ secrets.ACR_USERNAME }}
    password: ${{ secrets.ACR_PASSWORD }}
    image: myapp
    tag: latest
```

---

# Validation

Before pushing the image, this action verifies that:

- Registry is provided.
- Username is provided.
- Password is provided.
- Image name is provided.
- Image tag is provided.
- Docker is installed.
- The Docker image exists locally.

If any validation fails, the workflow stops immediately with a clear error message.

Example:

```text
::error::Docker image 'myapp:latest' does not exist.
```

---

# Push Flow

```text
Validate Inputs
        │
        ▼
Verify Docker
        │
        ▼
Verify Local Image
        │
        ▼
Docker Login
        │
        ▼
Prepare Image
        │
        ▼
Push Image
        │
        ▼
Docker Logout
```

---

# Security

This action follows Docker security best practices:

- Uses `docker login --password-stdin`.
- Never exposes registry credentials in workflow logs.
- Verifies the local image before pushing.
- Logs out from the registry after completion.

---

# Notes

- The Docker image must already exist locally.
- This action does not build Docker images.
- Build the image first using the **Docker Build** action.
- Authentication is performed using the supplied registry credentials.
- Supports Docker Hub and any OCI-compatible registry.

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
