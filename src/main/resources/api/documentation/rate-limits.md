# Rate Limits

Customer Salesforce API enforces rate limits to protect the CRM and to keep usage fair across consumers.

The numeric limits are configured in Anypoint API Manager rate-limiting policies, and this chapter mirrors them for consumers. Limits apply per client application (`client_id`). The `/alive` and `/ready` probes aren't rate-limited.

## Limits by SLA tier

| Tier | Requests per minute | Burst | Daily cap |
|------|---------------------|-------|-----------|
| Gold | 600 | 50 | 500,000 |
| Silver | 300 | 25 | 250,000 |
| Bronze | 60 | 10 | 50,000 |

The applicable tier is the consumer's contract tier in Anypoint Exchange. This API's own `(common.slaTier)` is Silver.

## Response headers

Every response on a rate-limited operation includes the following headers:

| Header | Meaning |
|--------|---------|
| `X-RateLimit-Limit` | Requests allowed in the current window |
| `X-RateLimit-Remaining` | Requests remaining in the current window |
| `X-RateLimit-Reset` | UTC epoch seconds when the window resets |

## When you exceed the limit

- The API returns HTTP `429 Too Many Requests` with the org error envelope, `errorCategory: SECURITY_VIOLATION` and `errorCode: CUST-SEC-001`.
- The response includes a `Retry-After` header, the minimum number of seconds to wait before retrying.
- Repeated violations can lead to a temporary block. Contact the Sales team if that happens (see [Support](support.md)).

## Best practices

- **Honour `Retry-After`.** Don't retry a `429` without backing off.
- Use **exponential backoff with jitter** for retryable errors (`429` and `503`).
- **Cache reference data** in the calling process API where your data rules allow it, instead of reading the same record repeatedly.
- Monitor `X-RateLimit-Remaining` proactively, so you slow down before you hit the limit.
