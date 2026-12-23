# Functional Tests (Postman) — setup & run

The [`functional-tests.yml`](workflows/functional-tests.yml) workflow runs the Postman functional
suite (happy paths, error handling, pagination, caching, health) against the **deployed CloudHub 2.0**
app, independent of build/MUnit/deploy. The run's **exit code is a quality gate** (the job fails on any
assertion failure); on failure a Slack alert fires. An **HTML report** is uploaded as an artifact and
published to GitHub Pages.

## Collection source — a per-app Cloud collection, run by UID
The job pulls the collection from the Postman Cloud workspace by UID (`postman login` +
`postman collection run <UID>`) and runs the **whole collection** (no `--folder`, because it holds only
this app's requests). Edit requests in Postman — not in this repo.

The collection is **`customer-salesforce-api`** (23 requests: happy paths, ERROR
HANDLING, PAGINATION, health), UID **`3257783-7363ee30-0d5d-455a-84da-b969b494856c`**, in workspace
`3a9a0be7-d1f9-4304-9db8-4296c871e116`. Its git-native source lives at
`postman/collections/customer-salesforce-api/` in the monorepo; re-push after edits
with `postman workspace push --push-strategy default`.

> **Why per-app and not the whole monolith:** the full `mule-ecommerce-postman-collection` (260
> requests) can't be imported to this Cloud workspace — it hits a plan/size limit (HTTP 403 at the
> collection-import endpoint). CI only needs this one app's ~23 requests, so we push a small per-app
> collection instead. Trade-off: it's a derived copy of the monolith's `CUSTOMER SALESFORCE API`
> folder, so keep the two in sync (or make the per-app collection the source going forward). The
> `--folder` input still exists for the day a multi-app CI collection is viable.

## One-time setup

### 1. Postman Cloud collection UID
Already pushed and recorded. Set it as a **repo variable**:

```bash
gh variable set POSTMAN_COLLECTION_UID --repo gmansoain/customer-salesforce-api --body "3257783-7363ee30-0d5d-455a-84da-b969b494856c"
```

### 2. Secrets (repo-level)
```bash
gh secret set POSTMAN_API_KEY             --repo gmansoain/customer-salesforce-api   # Postman API key (login)
gh secret set SLACK_WEBHOOK_URL           --repo gmansoain/customer-salesforce-api   # Slack incoming webhook
# Already present for deploy.yml — reused here as the gateway client_id/client_secret:
#   ANYPOINT_PLATFORM_CLIENT_ID, ANYPOINT_PLATFORM_CLIENT_SECRET
```

### 3. Environment variable (per GitHub Environment: Sandbox / Production)
`APP_HOSTNAME` — the deployed base host (e.g. `customer-salesforce-api-xxxx.<region>.cloudhub.io`,
no scheme, no path). Set on each environment you test:

```bash
gh variable set APP_HOSTNAME --repo gmansoain/customer-salesforce-api --env Sandbox --body "<host>"
```

(You can also pass a one-off `hostname` input when dispatching, which overrides `APP_HOSTNAME`.)

### 4. API Manager client application
The app enforces **Client-ID Enforcement**. Green runs need a client app whose `client_id`/`client_secret`
(the `ANYPOINT_PLATFORM_*` secrets) are authorized for this API instance — otherwise every request is
`401` with the error envelope (working as intended per rule `app-05`).

### 5. GitHub Pages
Pages must be enabled with **Deploy from a branch → `gh-pages` → / (root)** (same as the PR review
preview). The report is published under `gh-pages:/functional/customer-salesforce-api/<run#>/` and
`.../latest/`.

> **Security:** the Slack incoming-webhook URL is currently committed in the monorepo collection file
> (`Slack Test EMEA SA Channel.request.yaml`). **Rotate it** and keep it only in `SLACK_WEBHOOK_URL`
> and the collection's `slack_webhook_url_04ur` secret var.

## Run it
Actions → **Functional Tests (Postman)** → *Run workflow* → pick `target_env` (and optionally override
`hostname` / `folder`). The report link appears in the run's job summary and the uploaded
`functional-test-report` artifact.

## Notes
- The collection includes Create/Update/Delete requests — a run **writes real
  data** to the Salesforce SoR (the requests chain create→…→delete to clean up). Point it at a sandbox.
- The gate is the Postman run's exit code; the HTML report is best-effort and never changes the gate.
- No secrets, request headers or bodies are written into the report.
- Confirm the exact Postman CLI flags (`--folder`, `--reporters`, `--reporter-json-export`) against the
  installed CLI version on first run — they are version-dependent.

## Later (not yet implemented)
- Fold this same step into `deploy.yml` (replacing its current Postman step, which points at a
  non-existent path and installs the wrong CLI) so the deploy gate matches.
- Rollback remediation on failure (redeploy the previous Exchange app version, or scale down / remove
  the CH2 deployment) — needs last-good-version tracking.
