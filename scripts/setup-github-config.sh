#!/usr/bin/env bash
#
# setup-github-config.sh
# ----------------------
# One-time GitHub configuration for the customer-salesforce-api CI/CD workflows
# (pr-validation.yml + deploy.yml). Idempotent: re-running updates values in place.
#
# Scope model (personal account — repo/environment scoped; no org store):
#   - Repo secrets      : shared Anypoint/platform creds + SECURE_KEY
#   - Repo variables    : app-scoped CloudHub target + sizing
#   - Environment vars  : per-env (Sandbox/Production) identity + collector host
#   - Environment gate  : required reviewer on Production
#
# api.id is NOT configured here. The deploy workflow's APIM step finds-or-creates
# the API Manager instance at run time and passes the id to the deploy (-Dapi.id).
#
# Prerequisites:
#   - gh CLI authenticated:  gh auth status
#   - You are an admin of the repo below.
#
# Usage:
#   ./scripts/setup-github-config.sh                 # uses REPO default below
#   REPO=owner/name ./scripts/setup-github-config.sh # override target repo
#
# Notes / caveats:
#   - Secrets prompt interactively (nothing is echoed or stored on disk).
#   - Environment protection rules (the Production approval gate in step 4) require
#     a PUBLIC repo, or a PAID plan on a private repo. On free+private the gate is
#     accepted by the API but not enforced.
#   - Fill the placeholders: <otel-collector-host> per env, and the reviewer user id
#     in step 4 (get yours with: gh api user --jq .id).

set -euo pipefail

REPO="${REPO:-gmansoain/customer-salesforce-api}"

echo ">> Configuring GitHub for $REPO"
gh auth status >/dev/null

# ---------------------------------------------------------------------------
# 1) Repo secrets — prompts for each value, nothing echoed
# ---------------------------------------------------------------------------
echo ">> [1/4] Repo secrets (you'll be prompted for each)"
for s in \
  MULE_CLIENT_ID \
  MULE_CLIENT_SECRET \
  ANYPOINT_PLATFORM_CLIENT_ID \
  ANYPOINT_PLATFORM_CLIENT_SECRET \
  MULE_BG_ID \
  SECURE_KEY
do
  echo ">> Enter value for secret: $s"
  gh secret set "$s" --repo "$REPO"
done
# Optional — only to push post-deploy Postman run results to the Postman workspace:
# gh secret set POSTMAN_API_KEY --repo "$REPO"

# ---------------------------------------------------------------------------
# 2) Repo variables — app-scoped sizing + the CloudHub target
# ---------------------------------------------------------------------------
echo ">> [2/4] Repo variables"
gh variable set TARGET   --repo "$REPO" --body "GON-PS"
gh variable set REPLICAS --repo "$REPO" --body "1"
gh variable set CORES    --repo "$REPO" --body "0.2"
# Exchange-published API spec asset version the deploy's APIM step creates the instance from.
gh variable set API_ASSET_VERSION --repo "$REPO" --body "<exchange-spec-asset-version>"   # e.g. 1.0.0

# ---------------------------------------------------------------------------
# 3) GitHub Environments + per-env variables
#    (NO API_ID — the deploy computes api.id at run time)
# ---------------------------------------------------------------------------
echo ">> [3/4] Environments + per-env variables"
gh api -X PUT "repos/$REPO/environments/Sandbox"    >/dev/null
gh api -X PUT "repos/$REPO/environments/Production" >/dev/null

gh variable set ENVIRONMENT    --repo "$REPO" --env Sandbox    --body "Sandbox"
gh variable set APP_ENV        --repo "$REPO" --env Sandbox    --body "sbx"
gh variable set COLLECTOR_HOST --repo "$REPO" --env Sandbox    --body "<otel-collector-host>"
gh variable set APP_HOSTNAME   --repo "$REPO" --env Sandbox    --body "<deployed-base-host>"    # fill after first deploy

gh variable set ENVIRONMENT    --repo "$REPO" --env Production --body "Production"
gh variable set APP_ENV        --repo "$REPO" --env Production --body "prod"
gh variable set COLLECTOR_HOST --repo "$REPO" --env Production --body "<otel-collector-host>"
gh variable set APP_HOSTNAME   --repo "$REPO" --env Production --body "<deployed-base-host>"    # fill after first deploy

# ---------------------------------------------------------------------------
# 4) Production approval gate — required reviewer
#    Replace 0 with your GitHub user id:  gh api user --jq .id
# ---------------------------------------------------------------------------
echo ">> [4/4] Production approval gate (edit the reviewer id first)"
gh api -X PUT "repos/$REPO/environments/Production" --input - <<'JSON'
{ "reviewers": [ { "type": "User", "id": 0 } ] }
JSON

echo ">> Done. Review with: gh variable list --repo $REPO ; gh secret list --repo $REPO"
