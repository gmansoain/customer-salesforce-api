# Changelog

## 1.0.1 — 2026-12-02

### Changed
- The 401 and 403 examples in every scheme use the neutral codes
  `DOMAIN-AUTH-001` and `DOMAIN-AUTHZ-001` instead of `CTLG-*`.
- The schemes now depend on `ecommerce-common-errors` 1.1.0, whose 401
  description is no longer specific to `client_id` / `client_secret`.

## 1.0.0 — 2026-12-01

Initial release. Centralises every security scheme and challenge trait used
across the e-commerce APIs.

- `securitySchemes/mulesoft-client-id.raml` — MuleSoft Client ID Enforcement
  (`client_id` / `client_secret` headers). Copied from
  `catalog-products-sap-api-spec@2.0.3`, which carries the superset of 401/403
  examples (the Process copy had none).
- `securitySchemes/oauth2.raml` — OAuth 2.0 Client Credentials. Experience
  APIs (org guide §11). **Token endpoint is a placeholder.**
- `securitySchemes/jwt.raml` — Bearer JWT presented as `Authorization: Bearer`.
- `securitySchemes/basic-auth.raml` — HTTP Basic.
- `traits/bearer-challenge.raml` — `WWW-Authenticate` on 401/403 for `oauth2`
  and `jwt`.
- `traits/basic-challenge.raml` — `WWW-Authenticate` on 401 for `basicAuth`.

Not included: the `hasErrors` 401 description still reads "client_id /
client_secret", which is wrong for OAuth and JWT APIs. That text lives in
`ecommerce-common-errors`.
