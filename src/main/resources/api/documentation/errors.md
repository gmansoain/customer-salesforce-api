# Errors

Customer Salesforce API returns errors in the org-standard envelope (`ErrorResponse`) defined by the `ecommerce-common-errors` library. Treat `errorCategory` and `errorCode` as the stable contract. `message` is for humans and may change between releases.

## Error envelope

```json
{
  "errorCategory": "VALIDATION_ERROR",
  "errorCode": "CUST-VAL-001",
  "message": "Request body is invalid.",
  "correlationId": "6a3f9d2e-8c1b-4e7a-9d05-2f8b6e4c1a93",
  "timestamp": "2026-12-02T10:21:03.547Z",
  "details": [
    { "fieldName": "phone", "reason": "Must be a telephone number in E.164 format, starting with a plus sign and the country code, for example +441614960123.", "expectedValue": "E.164 format, for example +441614960123", "context": "Request body" }
  ]
}
```

| Field | Description |
|-------|-------------|
| `errorCategory` | One of ten canonical categories (`VALIDATION_ERROR`, `AUTHENTICATION_ERROR`, `AUTHORIZATION_ERROR`, `RESOURCE_NOT_FOUND`, `BUSINESS_RULE_VIOLATION`, `DEPENDENCY_FAILURE`, `NETWORK_ERROR`, `SYSTEM_ERROR`, `SECURITY_VIOLATION`, `UNKNOWN_ERROR`) |
| `errorCode` | Stable, machine-readable code in the format `<DOMAIN>-<CATEGORY>-NNN` (for example `CUST-VAL-001`). Use it for programmatic handling |
| `message` | Human-readable summary. May change between releases, so don't parse it |
| `correlationId` | Echoes the request's `X-Correlation-Id`, or the value the API generated. Quote it in support tickets |
| `timestamp` | ISO 8601 UTC instant when the error was generated |
| `details[]` | Field-level breakdown for validation and field-level business-rule errors. Absent when not applicable |

## HTTP status code mapping

| Status | Category | When this API returns it |
|--------|----------|--------------------------|
| 400 | `VALIDATION_ERROR` | Malformed payload, invalid query parameter, missing required field, or a phone number that isn't in E.164 format |
| 401 | `AUTHENTICATION_ERROR` | Missing or invalid credentials |
| 403 | `AUTHORIZATION_ERROR` | Authenticated, but the contract doesn't grant access to this operation |
| 404 | `RESOURCE_NOT_FOUND` | The account, contact or case doesn't exist, or the path isn't defined on this API |
| 405 | `VALIDATION_ERROR` | HTTP method not supported on this resource |
| 406 | `VALIDATION_ERROR` | Requested media type can't be produced |
| 409 | `BUSINESS_RULE_VIOLATION` | The CRM rejected the write, for example a contact whose email address is already in use |
| 415 | `VALIDATION_ERROR` | Request `Content-Type` not supported |
| 429 | `SECURITY_VIOLATION` | The consumer exceeded its rate limit. See [Rate Limits](rate-limits.md) |
| 500 | `SYSTEM_ERROR` / `UNKNOWN_ERROR` | Unexpected failure in this API |
| 501 | `SYSTEM_ERROR` | Operation not implemented |
| 503 | `DEPENDENCY_FAILURE` | The CRM is unavailable or overloaded |

## Error code catalog

Every `errorCode` this API can return:

| `errorCode` | `errorCategory` | HTTP | Trigger | Consumer action |
|-------------|-----------------|------|---------|-----------------|
| `CUST-VAL-001` | `VALIDATION_ERROR` | 400 | The request body is invalid. `details[]` names each field that failed | Correct the fields named in `details[]` and send the request again |
| `CUST-VAL-002` | `VALIDATION_ERROR` | 405 | The HTTP method isn't supported on this resource, for example `PUT` on an account | Use a method listed for the resource |
| `CUST-VAL-003` | `VALIDATION_ERROR` | 406 | The `Accept` header asks for a media type other than `application/json` | Send `Accept: application/json` |
| `CUST-VAL-004` | `VALIDATION_ERROR` | 415 | The `Content-Type` isn't supported: send `application/json` for create requests and `application/merge-patch+json` for updates | Send the correct `Content-Type` |
| `CUST-AUTH-001` | `AUTHENTICATION_ERROR` | 401 | `client_id` or `client_secret` is missing or invalid | Check the credentials. Don't retry until they are corrected |
| `CUST-AUTHZ-001` | `AUTHORIZATION_ERROR` | 403 | The credentials are valid, but the contract doesn't grant access | Ask the owning team for access |
| `CUST-RES-000` | `RESOURCE_NOT_FOUND` | 404 | The path isn't defined on this API | Check the path against the resource list |
| `CUST-RES-001` | `RESOURCE_NOT_FOUND` | 404 | No account has the identifier in the path | Check the `accountId`. The account may have been deleted |
| `CUST-RES-002` | `RESOURCE_NOT_FOUND` | 404 | No contact has the identifier in the path | Check the `contactId`. The contact may have been deleted |
| `CUST-RES-003` | `RESOURCE_NOT_FOUND` | 404 | No case has the identifier in the path | Check the `caseId`. The case may have been deleted |
| `CUST-BUS-001` | `BUSINESS_RULE_VIOLATION` | 409 | The CRM rejected the write, for example a contact whose email address another contact already uses. `details[]` names the field | Change the conflicting field, then send the request again |
| `CUST-DEP-001` | `DEPENDENCY_FAILURE` | 503 | The CRM is unavailable or overloaded | Retry with exponential backoff and jitter. Check `/ready` for the CRM status |
| `CUST-SEC-001` | `SECURITY_VIOLATION` | 429 | The consumer sent more requests than its contract allows in the current window. The response carries `Retry-After` | Wait the number of seconds in `Retry-After`, then retry with exponential backoff. See [Rate Limits](rate-limits.md) |
| `CUST-SYS-001` | `SYSTEM_ERROR` | 500 | An internal error occurred in this API | Retry later. If it persists, report the `correlationId` |
| `CUST-SYS-002` | `SYSTEM_ERROR` | 501 | The operation isn't implemented | Don't retry. Report the `correlationId` |
| `CUST-UNK-001` | `UNKNOWN_ERROR` | 500 | An unexpected error occurred. This fires an alert for investigation | Retry later. If it persists, report the `correlationId` |

## Field-level details for validation errors

For `400` responses, and `409` responses caused by a specific field, the `details[]` array describes each offending field:

```json
{
  "errorCategory": "BUSINESS_RULE_VIOLATION",
  "errorCode": "CUST-BUS-001",
  "message": "Business rule violation.",
  "correlationId": "b7d1e4f0-3a9c-4d28-a6e2-9c5f1b8d7e03",
  "timestamp": "2026-12-02T10:24:58.136Z",
  "details": [
    { "fieldName": "email", "reason": "Another contact already uses this email address.", "context": "Request body" }
  ]
}
```

`fieldName` uses JSON-style paths that match the request body structure. For parameters and headers, it uses the parameter or header name, with `context` set to `URL path parameter`, `Query parameter` or `HTTP header`. The `actualValue` of a detail is left out when the value is personal data, such as a phone number or an email address.

## Retrying

- `DEPENDENCY_FAILURE` and `NETWORK_ERROR` are retryable when transient. Use exponential backoff with jitter.
- A `429` is retryable after you wait the number of seconds in the `Retry-After` header.
- All other categories, apart from the `429` above, aren't retryable unless the request changes.
- `GET` and `DELETE` are safe to retry. A repeated `DELETE` on a missing record returns `404`.
- Don't retry a `POST` without checking first. Version 1 has no `Idempotency-Key` header, so a retried create can make a duplicate record. The process API that calls this API should handle retry safety for creates.

## Localization

- `errorCategory` and `errorCode` are never localized. They're part of the contract.
- Messages and `details[].reason` are returned in English only, the default locale. The API doesn't negotiate `Accept-Language` in version 1.
