# E-commerce Common Security

RAML 1.0 Library — every security scheme and challenge trait shared by the
e-commerce APIs. Security assets are managed here, not in individual specs.
Companion to [`ecommerce-common-errors`](../ecommerce-common-errors-spec/README.md)
(error envelope, `hasErrors`) and [`ecommerce-common-fragments`](../ecommerce-common-fragments-spec/README.md)
(pagination, correlation, health).

Published to Anypoint Exchange under the project business group
(`98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2`) as `ecommerce-common-security`
(classifier `raml-fragment`). Depends on `ecommerce-common-errors` 1.1.0.

## What's inside

| Name | Kind | Used by | Status |
|---|---|---|---|
| `mulesoftClientId` | scheme (Pass Through) | Process, System APIs | In use |
| `oauth2` | scheme (OAuth 2.0 Client Credentials) | Experience APIs | Not yet used. **Token endpoint is a placeholder.** |
| `jwt` | scheme (Pass Through, Bearer JWT) | APIs receiving an external token | Not yet used |
| `basicAuth` | scheme (Basic Authentication) | Exceptional cases only | Not yet used |
| `bearerChallenge` | trait | `oauth2`, `jwt` operations | Not yet used |
| `basicChallenge` | trait | `basicAuth` operations | Not yet used |

## Consuming the library

```raml
#%RAML 1.0
title: Your API

uses:
  errors:   exchange_modules/98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2/ecommerce-common-errors/1.1.0/ecommerce-common-errors.raml
  security: exchange_modules/98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2/ecommerce-common-security/1.0.1/ecommerce-common-security.raml

types:
  ErrorResponse: errors.ErrorResponse   # required: ErrorResponse refers to ErrorDetail by name
  ErrorDetail:   errors.ErrorDetail

securedBy: [security.mulesoftClientId]

/your-resource:
  is: [errors.hasErrors]
  get:
    ...

/your-oauth-resource:
  is: [errors.hasErrors, security.bearerChallenge]
  securedBy: [security.oauth2: { scopes: [customers:read] }]
  get:
    ...
```

Add the dependency to your `exchange.json`:

```json
{
  "groupId": "98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2",
  "assetId": "ecommerce-common-security",
  "version": "1.0.1",
  "classifier": "raml",
  "packaging": "zip"
}
```

## Notes for consumers

- **Layer rules decide the scheme, not the fragment.** Process and System APIs
  declare `mulesoftClientId` only. Experience APIs declare `oauth2` (org guide §11).
  Declaring a scheme here does not permit an API to use it.
- **Scheme 401/403 responses are documentation only.** A scheme's describedBy
  responses do not reach operations. The operation's 401/403 come from
  `errors.hasErrors`, plus the challenge trait where one applies.
- **Pass Through schemes do not appear in OAS exports.** `mulesoftClientId` and
  `jwt` are Pass Through, which OpenAPI cannot represent.
- **Scheme keys carry the library prefix.** `securedBy: [security.mulesoftClientId]` gives the scheme the OpenAPI key `security.mulesoftClientId`. Clients generated from the OAS export will see that name.
- **Scopes are per operation.** The fragment does not list scopes, because they
  belong to each API.

## Versioning

SemVer:
- **Patch** — doc / example text changes.
- **Minor** — new schemes, traits or optional settings.
- **Major** — renaming or removing a scheme or trait, or changing a scheme's
  transport (for example, header name). Requires a coordinated bump across
  every consuming API.

## Related

- Changelog: [`CHANGELOG.md`](./CHANGELOG.md)
