# Support

## Owner

**Team:** Sales team
**Slack:** #mule-ecommerce-sales-support
**Email:** mule-ecommerce-sales@gon.com
**On-call:** Sales Integrations on-call rota in PagerDuty, covering 08:00–20:00 UK time on business days for Silver-tier APIs

## Reporting an issue

1. Capture the `correlationId` from the error response, or your request's `X-Correlation-Id` if the call timed out.
2. Note the environment (DEV, TEST, UAT or PROD), the endpoint, the HTTP method and the approximate timestamp.
3. Open a ticket in the SALESINT Jira project using the **API Issue** template, or post in the Slack channel above for quick triage.

## Security incidents

Don't post security issues in public channels. Email mule-ecommerce-security@gon.com, which reaches the security on-call engineer.

## SLAs

This API's tier is **Silver**, with a monthly availability target of 99.5%.

| Tier | Severity | Response | Resolution target |
|------|----------|----------|-------------------|
| Silver | Sev 1, outage | 30 minutes | 4 hours |
| Silver | Sev 2, degraded | 2 hours | 1 business day |
| Silver | Sev 3, minor | 1 business day | 5 business days |

The applicable tier matches this API's `(common.slaTier)` annotation value.

## Status page and dashboards

- Status: the **Customer Salesforce API, Production** dashboard in Anypoint Monitoring.
- Health endpoints (see [Environments](environments.md)): `http://api-prod.gon.com/v1/alive` (liveness) and `http://api-prod.gon.com/v1/ready` (readiness). Both are registered with Anypoint Monitoring, and alerting follows the Silver tier.

## Documentation

- [API reference in Anypoint Exchange](https://anypoint.mulesoft.com/exchange/98b7f48b-6753-4ba8-bcf3-7c0fb76bb6f2/customer-salesforce-api/)
- [Authentication](authentication.md)
- [Errors](errors.md)
- [Changelog](changelog.md)
