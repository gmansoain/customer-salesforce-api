# Getting Started

## Prerequisites

- A `client_id` and `client_secret` for the target environment. See [Authentication](authentication.md).
- The base URL for the target environment. See [Environments](environments.md).
- An HTTP client, such as curl, Postman or your preferred library.

## Your first call

Export your credentials as environment variables, so they don't end up in your shell history or scripts:

```bash
export CLIENT_ID=YOUR_CLIENT_ID          # issued with your contract in Anypoint Exchange
export CLIENT_SECRET=YOUR_CLIENT_SECRET
```

Then list the first account in Production:

```bash
curl -X GET "http://api-prod.gon.com/v1/accounts?limit=1" \
  -H "client_id: $CLIENT_ID" \
  -H "client_secret: $CLIENT_SECRET" \
  -H "X-Correlation-Id: $(uuidgen | tr '[:upper:]' '[:lower:]')" \
  -H "Accept: application/json"
```

`X-Correlation-Id` is optional. If you leave it out, the API generates one and returns it in the response. If you send it, it must be a valid v4 UUID, and malformed values are rejected with `400`. Supply your own whenever the call is part of a wider flow, so the whole chain can be traced end to end.

### Expected response (200 OK)

```
X-Correlation-Id: 5f9c2e1a-3b8d-4f7e-9a1c-2d4e6f8a0b3c
X-Total-Count: 3
X-Offset: 0
X-Limit: 1
```

```json
[
  {
    "accountId": "001Qy00000KpLx7IAF",
    "name": "Northgate Electronics Ltd",
    "accountType": "CUSTOMER_DIRECT",
    "industry": "Electronics",
    "phone": "+441614960123",
    "website": "https://www.northgate-electronics.example",
    "billingAddress": {
      "street": "27 Oldham Street",
      "city": "Manchester",
      "stateProvince": "Greater Manchester",
      "postalCode": "M4 1LE",
      "countryCode": "GB"
    },
    "shippingAddress": {
      "street": "Unit 4, Trafford Park Road",
      "city": "Manchester",
      "stateProvince": "Greater Manchester",
      "postalCode": "M17 1PA",
      "countryCode": "GB"
    },
    "description": "Retailer of consumer electronics with six stores in the North West of England. Trade orders are placed through the partner portal.",
    "createdAt": "2026-11-24T09:12:41Z",
    "lastModifiedAt": "2026-11-24T09:12:41Z"
  }
]
```

The response carries `X-Correlation-Id`, matching your request or holding the value the API generated. The `X-Total-Count`, `X-Offset` and `X-Limit` headers describe the page. Use `offset` to request the next one.

## Forward-compatibility note

Responses may include fields that aren't documented in the spec, and consumers must **ignore unknown fields**. New non-breaking response fields are added over time, and clients that reject unknown fields will fail unnecessarily.

## Next steps

- [API reference in Anypoint Exchange](https://anypoint.mulesoft.com/exchange/98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2/customer-salesforce-api/)
- [Overview](overview.md): what the API does and who uses it
- [Errors](errors.md): error envelope and code catalog
- [Rate Limits](rate-limits.md): limits per tier and how to handle `429`
- [Support](support.md): owner, on-call and issue reporting
