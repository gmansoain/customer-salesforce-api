# E-commerce Common Fragments

RAML 1.0 Library — cross-cutting traits, health-probe types and governance
annotation types shared by every
e-commerce API in the suite (System, Process, Experience). Companion to
[`ecommerce-common-errors`](../ecommerce-common-errors-spec/README.md), which
owns the error envelope and `hasErrors` trait.

Published to Anypoint Exchange under the project business group
(`98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2`) as `ecommerce-common-fragments`
(classifier `raml-fragment`).

## What's inside

| File | Role |
|---|---|
| `ecommerce-common-fragments.raml` | Library entry point. Exposes `correlatable`, `paginated`, `HealthAlive`, `HealthReady`, `HealthDependency` and the seven annotation types. |
| `traits/correlatable.raml` | Optional `X-Correlation-Id` request header (RFC 4122 v4 UUID). |
| `traits/paginated.raml` | `offset` (default 0) / `limit` (default 50, max 200) query parameters and the `X-Total-Count`, `X-Offset`, `X-Limit` headers on the 200 response. |
| `types/HealthAlive.raml` | Payload of `GET /alive`. |
| `traits/customer-operation.raml` | `customerOperation` — Experience API operations. Stamps `audience: external` and `compliance` (GDPR, PCI-DSS). |
| `traits/internal-operation.raml` | `internalOperation` — Process and System API operations. Stamps `audience: internal`. |
| `traits/partner-integration.raml` | `partnerIntegration` — stamps `audience: partner` and `compliance` (GDPR, PCI-DSS). |
| *(inline in the library)* `HealthReady`, `HealthDependency` | Payload of `GET /ready` and its recursive dependency node. Both are inline: `HealthDependency` cannot `!include` itself, and an included `HealthReady` would resolve `HealthDependency` in the consumer's scope. |
| `annotationTypes/*.raml` | `audience`, `slaTier`, `owner`, `costCenter`, `compliance`, `deprecated`, `lastModifiedBy`. One file each. |
| *(inline in the library)* `layer`, `domain`, `lifecycle` | API-root annotations. Inline because AMF ignores `allowedTargets` on an included annotation type file. |

## Consuming the library

```raml
#%RAML 1.0
title: Your API

uses:
  errors: exchange_modules/98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2/ecommerce-common-errors/1.1.0/ecommerce-common-errors.raml
  common: exchange_modules/98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2/ecommerce-common-fragments/2.0.0/ecommerce-common-fragments.raml

types:
  HealthAlive:      common.HealthAlive
  HealthReady:      common.HealthReady
  HealthDependency: common.HealthDependency

/your-resource:
  is: [common.correlatable, errors.hasErrors]
  get:
    is: [common.paginated]
```

Add the dependency to your `exchange.json`:

```json
{
  "groupId": "98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2",
  "assetId": "ecommerce-common-fragments",
  "version": "2.0.0",
  "classifier": "raml",
  "packaging": "zip"
}
```

`paginated` declares the pagination response headers, so do **not** redeclare
`X-Total-Count` / `X-Offset` / `X-Limit` on the operation — only the 200
`description`, `body` and example.

## Governance annotations

Ten annotation types describe what an API is, who it is for and who owns it.
Apply them with the library prefix.

| Annotation | Value | Where to apply |
|---|---|---|
| `(common.layer)` | `experience-api` \| `process-api` \| `system-api` | API root only |
| `(common.domain)` | `catalog` \| `pricing` \| `inventory` \| `cart` \| `order` \| `payment` \| `shipping` \| `customer` \| `promotion` \| `return` \| `notification` \| `search` | API root only |
| `(common.lifecycle)` | `draft` \| `beta` \| `stable` \| `deprecated` \| `retired` | API root only |
| `(common.audience)` | `external` \| `internal` \| `partner` | API root, or per operation via the traits below |
| `(common.slaTier)` | `bronze` \| `silver` \| `gold` | API root |
| `(common.owner)` | team or person, e.g. `catalog-platform@leno.com` | API root |
| `(common.costCenter)` | finance unit | API root |
| `(common.compliance)` | `{ regulations: [PCI-DSS \| GDPR \| CCPA \| PSD2, ...], notes? }`, at least one regulation | per operation (set by the traits), or API root |
| `(common.deprecated)` | `true` \| `false` | an operation or resource that is deprecated |
| `(common.lastModifiedBy)` | person or system | rarely; changes on every edit |

`layer`, `domain` and `lifecycle` are enforced as API-root only: applying one
to a resource or operation fails to parse. Their values line up with the
Exchange asset facets (API Layer tag, Business Domain category, Lifecycle tag).

```raml
(common.compliance):
  regulations: [PCI-DSS, GDPR]
  notes: Card data must be tokenised and all tokens encrypted in transit.
```

Three traits classify an operation by audience. Apply **exactly one** per
operation; applying two would set `audience` twice. The layer decides which:
every operation of an Experience API takes `customerOperation`, and every
operation of a Process or System API takes `internalOperation`.

| Trait | Audience | Applies to |
|---|---|---|
| `common.customerOperation` | `external` | Every operation of an Experience API |
| `common.internalOperation` | `internal` | Every operation of a Process or System API, and `/alive` and `/ready` |
| `common.partnerIntegration` | `partner` | Operations offered to partners under contract; no layer rule yet |

```raml
(common.layer): system-api             # API root only
(common.domain): catalog
(common.lifecycle): stable
(common.audience): internal            # API root: who may call this API
(common.slaTier): silver
(common.owner): catalog-platform@leno.com

/products:
  get:
    is: [common.paginated, common.internalOperation]
  post:
    is: [common.internalOperation]
```

The traits deliberately do not set `slaTier` or `owner`: those are per-API
facts, and repeating them per operation would contradict the API root.

## Versioning

SemVer:
- **Patch** — doc / example text changes.
- **Minor** — new traits or types, new optional parameters or headers.
- **Major** — changing or removing an existing parameter, header, type shape,
  or trait name. Requires a coordinated bump across every consuming API.

## Related

- Error envelope and `hasErrors`: [`ecommerce-common-errors-spec`](../ecommerce-common-errors-spec/README.md)
- Changelog: [`CHANGELOG.md`](./CHANGELOG.md)
