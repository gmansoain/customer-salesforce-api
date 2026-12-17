# Environments

Customer Salesforce API is available in the following environments. Each environment uses its own base URL, credentials and backing data.

## Environment list

| Environment | Purpose | Base URL | Notes |
|-------------|---------|----------|-------|
| DEV | Active development | `http://api-dev.gon.com/v1` | Ask the Sales team for credentials (see [Support](support.md)) |
| TEST | Integration testing | `http://api-test.gon.com/v1` | Ask the Sales team for credentials |
| UAT | User acceptance | `http://api-uat.gon.com/v1` | Ask the Sales team for credentials |
| PROD | Production | `http://api-prod.gon.com/v1` | Live CRM data; access by approved contract only |

The `{environment}` part of the base URL is one of `dev`, `test`, `uat` or `prod`.

This is a System API, so every base URL uses `http://`. TLS terminates at the gateway.

## Credentials per environment

- Request credentials for each environment through Anypoint Exchange, as described in [Authentication](authentication.md). The Sales team approves each contract.
- Credentials aren't portable across environments. A non-production `client_id` won't authenticate in PROD.

## Connectivity

- PROD is reached at `http://api-prod.gon.com/v1`.
- Connectivity requirements for the non-production environments are provided together with access.

## Data refresh and freshness

- PROD serves live data from the CRM, and is never refreshed from a non-production source.
- Each non-production environment's refresh cadence is provided together with access.

## Health checks

Each environment exposes two unauthenticated probes. For PROD:

```
http://api-prod.gon.com/v1/alive    # liveness: the application process is running
http://api-prod.gon.com/v1/ready    # readiness: status of the CRM dependency
```

The other environments use the same paths on their own host.

- `/alive` returns `200 OK` while the process is running.
- `/ready` returns `200 OK` with `status` set to `OK` when the CRM is reachable. It returns `503 Service Unavailable` with `status: OFFLINE` when the API can't serve business requests. This API has a single dependency, so it never reports `DEGRADED`.
