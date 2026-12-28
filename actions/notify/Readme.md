# Notify

Send build, security scan, and deployment status notifications to Slack or Discord through an incoming webhook.

This action builds a provider-specific message (a Slack attachment or a Discord embed), colors it by status, links it to the workflow run, and posts it to the webhook URL you provide.

---

# Features

- Supports Slack and Discord incoming webhooks.
- Colors the message by status (green for success, red for failure, gray for cancelled, blue for anything else).
- Links the message to the GitHub Actions run.
- Builds a default summary (repository, ref, commit, actor) when no custom message is given.
- Masks the webhook URL in the logs.
- Retries the request on transient network errors.
- A failed notification logs a warning by default, so it does not break the pipeline.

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
      <td><code>provider</code></td>
      <td>Notification provider: <code>slack</code> or <code>discord</code>.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>webhook-url</code></td>
      <td>Incoming webhook URL stored in GitHub Secrets. Must start with <code>https://</code>.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>status</code></td>
      <td>Status to report, for example <code>success</code>, <code>failure</code> or <code>cancelled</code>. Usually <code>${{ job.status }}</code>.</td>
      <td>✅</td>
      <td>—</td>
    </tr>
    <tr>
      <td><code>message</code></td>
      <td>Custom message text. Supports multi-line text.</td>
      <td>❌</td>
      <td>Repository, ref, commit and actor</td>
    </tr>
    <tr>
      <td><code>title</code></td>
      <td>Title shown above the message.</td>
      <td>❌</td>
      <td><code>&lt;workflow name&gt;: &lt;status&gt;</code></td>
    </tr>
    <tr>
      <td><code>fail-on-error</code></td>
      <td>Fail the step when the webhook request fails. When <code>false</code>, a failed request only logs a warning.</td>
      <td>❌</td>
      <td><code>false</code></td>
    </tr>
  </tbody>
</table>

---

# Examples

## Notify Slack When a Job Finishes

Use `if: always()` so the notification is also sent when an earlier step fails.

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/notify@v1
  if: always()
  with:
    provider: slack
    webhook-url: ${{ secrets.SLACK_WEBHOOK_URL }}
    status: ${{ job.status }}
```

---

## Notify Discord Only on Failure

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/notify@v1
  if: failure()
  with:
    provider: discord
    webhook-url: ${{ secrets.DISCORD_WEBHOOK_URL }}
    status: failure
```

---

## Security Scan Result

```yaml
- name: Security Scan
  id: scan
  continue-on-error: true
  uses: mohamedtalaat2003/Con-Dep-Kit/actions/security-scan@v1
  with:
    image: my-app:latest

- uses: mohamedtalaat2003/Con-Dep-Kit/actions/notify@v1
  if: always()
  with:
    provider: slack
    webhook-url: ${{ secrets.SLACK_WEBHOOK_URL }}
    status: ${{ steps.scan.outcome }}
    title: Security scan
```

---

## Deployment Notice with a Custom Message

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/notify@v1
  if: always()
  with:
    provider: discord
    webhook-url: ${{ secrets.DISCORD_WEBHOOK_URL }}
    status: ${{ job.status }}
    title: Deploy to production
    message: |
      Version ${{ github.ref_name }} deployed by ${{ github.actor }}.
      Environment: production
```

---

## Fail the Job if the Notification Cannot Be Sent

```yaml
- uses: mohamedtalaat2003/Con-Dep-Kit/actions/notify@v1
  with:
    provider: slack
    webhook-url: ${{ secrets.SLACK_WEBHOOK_URL }}
    status: success
    fail-on-error: true
```

---

# Validation

Before sending, this action verifies that:

- `provider` is `slack` or `discord` (case-insensitive).
- `webhook-url` is provided and starts with `https://`.
- `status` is provided.
- `fail-on-error` is either `true` or `false`.
- Required tools (`curl` and `jq`) are available.

If validation fails, the workflow stops with a clear error message.

Example:

```text
::error::provider must be 'slack' or 'discord', got 'teams'.
```

---

# Status Colors

| Status | Color |
| :--- | :--- |
| `success`, `succeeded`, `passed` | Green |
| `failure`, `failed`, `error` | Red |
| `cancelled`, `canceled`, `skipped` | Gray |
| Anything else | Blue |

---

# Notes

- Create a Slack webhook under **Apps > Incoming Webhooks**, or a Discord webhook under **Server Settings > Integrations > Webhooks**, and store the URL as a repository secret.
- Discord limits embed titles to 256 characters and descriptions to 4096 characters; longer text is cut.
- `curl` and `jq` are preinstalled on GitHub-hosted runners. Self-hosted runners need both.

---

# License

This project is licensed under the MIT License.
