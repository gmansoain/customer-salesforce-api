# Changelog

## 1.1.0 — 2026-12-02

### Added
- `traits/rate-limited.raml`: the `rateLimited` trait. It adds the
  `X-RateLimit-Limit`, `X-RateLimit-Remaining` and `X-RateLimit-Reset` headers
  to the success response (`successStatus` parameter) and a `429` response with
  `Retry-After`, the standard envelope and the example `rateLimitExceeded`.
- `examples/ErrorResponse-DOMAIN-SEC-001.json`: the `429` example.

### Changed
- The examples and the `hasErrors` descriptions are domain-neutral. They use
  the placeholder prefix `DOMAIN` instead of `CTLG`, and no longer mention
  products, SAP or a database schema. The 20 example files are renamed
  `ErrorResponse-DOMAIN-*.json`, and the 404 example key `productNotFound` is
  now `resourceNotFound`. An API that wants its own examples, such as the
  catalog ones, keeps them in its own project.
- The 401 description no longer says `client_id` / `client_secret`, so it fits
  OAuth and JWT APIs too.

### Fixed
- `ErrorResponse` and `ErrorDetail` are declared inline in the library file.
  As separate included files, `ErrorResponse` resolved `ErrorDetail` in the
  consumer's scope and failed with `Unresolved reference 'ErrorDetail'` unless
  the consumer aliased the type. The `types/` folder is removed.

## 1.0.0 — 2026-10-15

Initial release. Extracted from `catalog-products-sap-api-spec@2.0.1`:

- `types/ErrorResponse.raml` — envelope datatype.
- `types/ErrorDetail.raml` — field-level detail datatype.
- `traits/has-errors.raml` — standard 4xx/5xx response set (11 responses):
  400, 401, 403, 404, 405, 406, 409, 415, 500, 501, 503.
- 20 example payloads keyed on `CTLG-*` codes.

No shape changes vs. the original catalog spec — this release just moves
the assets into a reusable location.
