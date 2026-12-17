# Changelog

## 2.0.0 — 2026-12-02

### Changed
- **Breaking:** the `domain` annotation values are now singular: `orders` →
  `order`, `payments` → `payment`, `customers` → `customer`, `promotions` →
  `promotion`, `returns` → `return` and `notifications` → `notification`.
  `catalog`, `pricing`, `inventory`, `cart`, `shipping` and `search` are
  unchanged. An API that uses one of the old values must switch to the new one
  when it moves to 2.0.0. Removing a value from the enum is a breaking change,
  hence the major version.

## 1.1.0 — 2026-12-02

### Added
- Annotation types `layer` (`experience-api` | `process-api` | `system-api`),
  `domain` (`catalog`, `pricing`, `inventory`, `cart`, `orders`, `payments`,
  `shipping`, `customers`, `promotions`, `returns`, `notifications`, `search`)
  and `lifecycle` (`draft` | `beta` | `stable` | `deprecated` | `retired`).
  All three are API-root only (`allowedTargets: API`) and are declared inline
  in the library, because AMF ignores `allowedTargets` on an included
  annotation type file.

### Changed
- **Breaking vs 1.0.1:** `slaLevel` is renamed `slaTier` (same values:
  `bronze`, `silver`, `gold`). APIs moving to 1.1.0 must rename
  `(common.slaLevel)` to `(common.slaTier)`.
- **Breaking vs 1.0.1:** `compliance.regulations` is now an enum of e-commerce
  regulations (`PCI-DSS`, `GDPR`, `CCPA`, `PSD2`) with at least one unique
  entry. The free-form strings of the legacy library (for example
  `ISO20022`, a banking messaging standard) are no longer accepted. The
  audience traits already use `GDPR` and `PCI-DSS`.
- The audience trait descriptions now refer to `slaTier`.

## 1.0.1 — 2026-12-02

### Added
- Seven annotation types, ported from the legacy `gon-common-api-fragments`
  library (1.0.11): `audience` (`external` | `internal` | `partner`),
  `slaLevel` (`bronze` | `silver` | `gold`), `owner`, `costCenter`,
  `compliance` (`regulations[]`, optional `notes`), `deprecated` (boolean) and
  `lastModifiedBy`. One file each under `annotationTypes/`. Types, enums and
  descriptions are unchanged; a `displayName` was added to each, as the org
  guide requires. Apply with the library prefix, e.g.
  `(common.audience): internal`.
- Three operation-level traits that stamp the audience annotations, redefined
  for e-commerce (the legacy `external-operation`, `internal-maintenance` and
  `partner-integration` traits hard-coded banking-era values and
  `example.com` owners and cost centers, so they were not ported as-is):
  - `customerOperation` — `audience: external`, `compliance: GDPR, PCI-DSS`.
    Every operation of an Experience API.
  - `internalOperation` — `audience: internal`. Every operation of a Process
    or System API, and the `/alive` / `/ready` probes.
  - `partnerIntegration` — `audience: partner`, `compliance: GDPR, PCI-DSS`.
    Operations offered to partners under contract.
  The traits set `audience` and `compliance` only. `slaLevel` and `owner` are
  per-API facts and belong at the API root.

### Fixed
- `HealthReady` is now declared inline in the library file, next to
  `HealthDependency`. In 1.0.0 it was an `!include`d file, and AMF resolved
  its `items: HealthDependency` against the **consumer's** scope. Any consumer
  that used the library without also aliasing `HealthDependency` in its own
  `types:` failed to parse with `Unresolved reference 'HealthDependency'`
  (for example an API using only `common.correlatable`). Consumers that already
  alias the Health types are unaffected, and the effective types are identical.
- Removed `types/HealthReady.raml`, which is no longer used.

## 1.0.0 — 2026-11-30

Initial release. Extracted from `catalog-products-sap-api-spec@2.0.2` and
`catalog-products-process-api-spec@2.0.0`, where these artifacts were
copy-pasted:

- `traits/correlatable.raml` — optional `X-Correlation-Id` request header
  (byte-identical to the previous local copies).
- `traits/paginated.raml` — `offset` / `limit` query parameters, plus the
  `X-Total-Count`, `X-Offset` and `X-Limit` headers on the 200 response.
  The headers were previously declared inline on each API's `GET /products`;
  folding them into the trait leaves the effective contract unchanged.
- `types/HealthAlive.raml`, `types/HealthReady.raml` and the recursive
  `HealthDependency` (declared inline in the library file). Descriptions and
  type-level example values were made API-neutral; per-API examples stay in
  each consuming spec.

Not included (deferred): `sortable`, the `mulesoft-client-id` security
scheme, `Money`, resource types.
