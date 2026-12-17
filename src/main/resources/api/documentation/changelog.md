# Changelog

All notable changes to Customer Salesforce API are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this API adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

The major version of every release matches the API's `version` field (`v<major>`) and the `/v<major>` segment in the `baseUri`.

## [1.1.0]

### Added
- Optional `email` filter on the contact list (`GET /contacts`), matching a single contact by exact email address (case-insensitive). Enables lookup of a customer's contact by email. Additive and backward compatible — the API `version` stays `v1`.

## [1.0.0]

### Added
- Initial specification of version `v1`.
- Account, contact and case resources. Each has list, get, create, update (partial, JSON Merge Patch) and delete operations.
- Pagination on every list operation, with `offset` and `limit` parameters.
- `accountId` filter on the contact and case lists, and `contactId` filter on the case list.
- Rate limiting on every account, contact and case operation: `X-RateLimit-Limit`, `X-RateLimit-Remaining` and `X-RateLimit-Reset` response headers, and a `429` response with `Retry-After`.
- Liveness and readiness probes at `/alive` and `/ready`.
- Error responses in the org error envelope, with `CUST` error codes.
- Base URI `http://api-{environment}.gon.com/v1`, where `environment` is `dev`, `test`, `uat` or `prod`.

### Changed
- Pinned to the published `ecommerce-common-fragments` 2.0.0, `ecommerce-common-errors` 1.1.0 and `ecommerce-common-security` 1.0.1. Their domain values are singular, and `customer` is one of them.
