# Authentication

Customer Salesforce API uses **MuleSoft Client ID Enforcement** at the gateway, which is the org standard for System APIs. Every request must carry a valid `client_id` and `client_secret`, and unauthenticated calls return `401 Unauthorized`.

## Obtaining credentials

1. Request access to this API for your client application in Anypoint Exchange, choosing the environment you need.
2. The Sales team reviews and approves the contract. You can then copy the issued `client_id` and `client_secret`.
3. Store the credentials in your secrets manager. Never commit them to source control.

## Sending credentials

Send the credentials on every request, as headers:

```
client_id: <your client_id>
client_secret: <your client_secret>
```

There is no token exchange: the credentials are sent on every call.

The liveness and readiness probes, `/alive` and `/ready`, are the only operations that don't need credentials.

## Authentication errors

| Status | Cause | Action |
|--------|-------|--------|
| 401 | Missing or invalid `client_id` / `client_secret` (`CUST-AUTH-001`) | Verify the credentials and retry |
| 403 | The credentials are valid, but the contract doesn't grant access to this operation (`CUST-AUTHZ-001`) | Request access from the Sales team (see [Support](support.md)) |
