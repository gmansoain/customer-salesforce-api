%dw 2.0

/**
 * appMappings — per-app override/extension layer for the
 * ecommerce-error-handling plugin's error lookup table.
 *
 * This is a System API for the CUSTOMER domain (CRM = Salesforce), so every
 * envelope it emits carries a CUST-* code (docs/error-handling-strategy.md
 * §5.2), not the plugin baseline's CTLG-*. Two groups of overrides:
 *
 *  1. Re-map the generic APIkit / APP:* error types the plugin already knows
 *     from CTLG-* onto the CUST-* equivalents.
 *  2. Add the Salesforce connector's own error namespace (SALESFORCE:*) so a
 *     CRM outage or a rejected write surfaces as the right CUST-DEP / CUST-BUS
 *     / CUST-VAL envelope instead of the UNKNOWN fallback.
 *
 * Resolution is the plugin's chain-of-defaults (APP_EXTRA_MAPPINGS wins), never
 * a `++` merge. SALESFORCE:* error type names come from the connector's
 * SalesforceErrorType enum (CONNECTIVITY, UNAVAILABLE, TIMEOUT, NOT_FOUND,
 * INVALID_INPUT, LIMIT_EXCEEDED, INSUFFICIENT_PERMISSIONS, ...).
 */

var APP_EXTRA_MAPPINGS = {
    // ─── APIkit — request/routing validation, CUST domain ───────────────
    "APIKIT:BAD_REQUEST":            { errorCategory: "VALIDATION_ERROR",        errorCode: "CUST-VAL-001", httpStatus: 400, messageTemplate: "Request body is invalid." },
    "APIKIT:METHOD_NOT_ALLOWED":     { errorCategory: "VALIDATION_ERROR",        errorCode: "CUST-VAL-002", httpStatus: 405, messageTemplate: "The HTTP method is not supported on this resource." },
    "APIKIT:NOT_ACCEPTABLE":         { errorCategory: "VALIDATION_ERROR",        errorCode: "CUST-VAL-003", httpStatus: 406, messageTemplate: "The requested media type cannot be produced." },
    "APIKIT:UNSUPPORTED_MEDIA_TYPE": { errorCategory: "VALIDATION_ERROR",        errorCode: "CUST-VAL-004", httpStatus: 415, messageTemplate: "The request Content-Type is not supported." },
    "APIKIT:NOT_FOUND":              { errorCategory: "RESOURCE_NOT_FOUND",      errorCode: "CUST-RES-000", httpStatus: 404, messageTemplate: "The requested resource does not exist." },
    "APIKIT:NOT_IMPLEMENTED":        { errorCategory: "SYSTEM_ERROR",            errorCode: "CUST-SYS-002", httpStatus: 501, messageTemplate: "This operation is not implemented." },

    // ─── Business errors raised by the Case flows via <raise-error APP:*> ─
    //  APP:NOT_FOUND is raised only by case-scoped flows here, so it maps to
    //  the case-not-found code (CUST-RES-003).
    "APP:NOT_FOUND":                 { errorCategory: "RESOURCE_NOT_FOUND",      errorCode: "CUST-RES-003", httpStatus: 404, messageTemplate: "Case not found." },
    "APP:CONFLICT":                  { errorCategory: "BUSINESS_RULE_VIOLATION", errorCode: "CUST-BUS-001", httpStatus: 409, messageTemplate: "Business rule violation." },
    "APP:UNAUTHORIZED":              { errorCategory: "AUTHENTICATION_ERROR",    errorCode: "CUST-AUTH-001", httpStatus: 401, messageTemplate: "Authentication required." },
    "APP:FORBIDDEN":                 { errorCategory: "AUTHORIZATION_ERROR",     errorCode: "CUST-AUTHZ-001", httpStatus: 403, messageTemplate: "Operation not permitted." },

    // ─── Salesforce connector (CRM system of record) downstream errors ───
    "SALESFORCE:CONNECTIVITY":            { errorCategory: "DEPENDENCY_FAILURE",   errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." },
    "SALESFORCE:UNAVAILABLE":             { errorCategory: "DEPENDENCY_FAILURE",   errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." },
    "SALESFORCE:TIMEOUT":                 { errorCategory: "DEPENDENCY_FAILURE",   errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." },
    "SALESFORCE:COMMUNICATION":           { errorCategory: "DEPENDENCY_FAILURE",   errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." },
    "SALESFORCE:FAULTY_RESPONSE":         { errorCategory: "DEPENDENCY_FAILURE",   errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." },
    "SALESFORCE:INVALID_RESPONSE":        { errorCategory: "DEPENDENCY_FAILURE",   errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." },
    "SALESFORCE:LIMIT_EXCEEDED":          { errorCategory: "DEPENDENCY_FAILURE",   errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." },
    "SALESFORCE:NOT_FOUND":               { errorCategory: "RESOURCE_NOT_FOUND",   errorCode: "CUST-RES-003", httpStatus: 404, messageTemplate: "Case not found." },
    "SALESFORCE:INVALID_INPUT":           { errorCategory: "VALIDATION_ERROR",     errorCode: "CUST-VAL-001", httpStatus: 400, messageTemplate: "Request body is invalid." },
    "SALESFORCE:INSUFFICIENT_PERMISSIONS":{ errorCategory: "AUTHORIZATION_ERROR",  errorCode: "CUST-AUTHZ-001", httpStatus: 403, messageTemplate: "Operation not permitted." },
    "SALESFORCE:MUTUAL_AUTHENTICATION_FAILED": { errorCategory: "DEPENDENCY_FAILURE", errorCode: "CUST-DEP-001", httpStatus: 503, messageTemplate: "Customer records are temporarily unavailable." }
}
