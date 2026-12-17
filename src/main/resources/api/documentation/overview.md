## Overview

Customer Salesforce API provides create, read, update, delete and filtered list access to customer accounts, contacts and support cases held in the CRM (customer relationship management) system of record.
It is part of the customer domain and is a System API: it exposes the CRM's records as they are, and it applies no business rules.
Account and contact records hold personal data, so the API is in scope for the GDPR (General Data Protection Regulation).

**Owner:** Sales team
**Contact:** mule-ecommerce-sales@gon.com
**SLA Tier:** Silver
**Lifecycle:** Stable

## What this API does

- Creates, reads, updates and deletes customer accounts.
- Creates, reads, updates and deletes contacts, the people who work for an account.
- Creates, reads, updates and deletes support cases, the issues and requests that customers raise.
- Lists accounts, contacts and cases page by page, and filters contacts by account and cases by account or contact.
- Reports its liveness at `/alive` and its readiness, including the CRM status, at `/ready`.

## Who uses this API

| Consumer | Use case |
|----------|----------|
| Customers API | A process API that reads and maintains account and contact records |
| Orders API | A process API that calls this API for the account and contact records it needs |
| Payments API | A process API that calls this API for the account and contact records it needs |

## Related APIs

- **Customers API**: upstream consumer. It is a process API that calls this System API.
- **Orders API**: upstream consumer. It is a process API that calls this System API.
- **Payments API**: upstream consumer. It is a process API that calls this System API.

## Discovery classification

These values are set on the Exchange asset only; the RAML has no field for them.

| Facet | Value |
|-------|-------|
| Visibility | internal |
| Integration Pattern | sync |
| Data Classification | data-restricted |

## Rate limits

See [Rate Limits](rate-limits.md).
