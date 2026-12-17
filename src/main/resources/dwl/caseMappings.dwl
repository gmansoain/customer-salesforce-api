%dw 2.0

/**
 * caseMappings — Salesforce Case <-> canonical Case transforms for the
 * customer-salesforce-api System API.
 *
 * The System tier is a thin adapter: it maps the CRM's own vocabulary
 * (Salesforce Case sObject field names and picklist labels) to the canonical
 * contract shape (customer-salesforce-api RAML: Case / CaseInput / CasePatch)
 * and back. No business rules, no aggregation.
 *
 * Picklist labels: Salesforce stores Status/Priority/Origin as title-case
 * labels ("New", "High", "Email"); the canonical contract uses UPPER_SNAKE
 * enums (NEW, HIGH, EMAIL). These helpers translate both directions.
 *
 * Instants: Salesforce returns audit fields (CreatedDate, ...) as datetimes;
 * the contract requires ISO 8601 UTC with a trailing Z. toIsoUtc normalises
 * them; absent optional instants (e.g. ClosedDate on an open case) stay null.
 */

/** The Salesforce fields this API reads back on a Case query. */
var CASE_FIELDS = "Id, CaseNumber, Subject, Description, Status, Priority, Origin, AccountId, ContactId, IsClosed, CreatedDate, ClosedDate, LastModifiedDate"

/**
 * Escape a value for safe inclusion inside a single-quoted SOQL string literal.
 * Backslash first, then single-quote, per SOQL reserved-character rules.
 * Defence in depth: the id/filter inputs are already APIkit-validated against
 * the RecordId pattern (^[a-zA-Z0-9]{18}$), so no metacharacter can reach here;
 * this guarantees SOQL safety even if that validation ever changes.
 */
fun soqlEscape(v) = ((v default "") as String)
  replace "\\" with "\\\\"
  replace "'" with "\\'"

/** Canonical UPPER_SNAKE enum -> Salesforce title-case picklist label. */
fun toSfStatus(canonical) = canonical match {
  case "NEW"       -> "New"
  case "WORKING"   -> "Working"
  case "ESCALATED" -> "Escalated"
  case "CLOSED"    -> "Closed"
  else             -> canonical
}
fun toSfPriority(canonical) = canonical match {
  case "HIGH"   -> "High"
  case "MEDIUM" -> "Medium"
  case "LOW"    -> "Low"
  else          -> canonical
}
fun toSfOrigin(canonical) = canonical match {
  case "PHONE" -> "Phone"
  case "EMAIL" -> "Email"
  case "WEB"   -> "Web"
  else         -> canonical
}

/** Salesforce picklist label -> canonical UPPER_SNAKE enum. */
fun toCanonicalEnum(sf) = if (sf == null) null else upper(sf as String)

/** Salesforce datetime -> ISO 8601 UTC string with trailing Z (null-safe). */
fun toIsoUtc(v) =
  if (v == null) null
  else ((v as DateTime) >> |+00:00|) as String {format: "yyyy-MM-dd'T'HH:mm:ss'Z'"}

/**
 * One Salesforce Case record (a Map of sObject fields) -> canonical Case.
 * Optional fields are emitted only when Salesforce returned a non-null value,
 * so the response never carries nulls the contract marks absent.
 */
fun toCanonicalCase(r) = {
  caseId:         r.Id,
  caseNumber:     r.CaseNumber,
  subject:        r.Subject,
  (description:   r.Description)      if (r.Description != null),
  status:         toCanonicalEnum(r.Status),
  (priority:      toCanonicalEnum(r.Priority)) if (r.Priority != null),
  (origin:        toCanonicalEnum(r.Origin))   if (r.Origin != null),
  (accountId:     r.AccountId)        if (r.AccountId != null),
  (contactId:     r.ContactId)        if (r.ContactId != null),
  isClosed:       (r.IsClosed default false) as Boolean,
  createdAt:      toIsoUtc(r.CreatedDate),
  (closedAt:      toIsoUtc(r.ClosedDate)) if (r.ClosedDate != null),
  lastModifiedAt: toIsoUtc(r.LastModifiedDate)
}

/**
 * Canonical CaseInput -> Salesforce Case field map for a create.
 * Only fields the consumer supplied are sent; Salesforce applies its own
 * defaults (Status=New, Priority=Medium) for omitted picklists.
 */
fun toSfCreate(caseInput) = {
  Subject: caseInput.subject,
  (Description: caseInput.description) if (caseInput.description != null),
  (Status:      toSfStatus(caseInput.status))     if (caseInput.status != null),
  (Priority:    toSfPriority(caseInput.priority))  if (caseInput.priority != null),
  (Origin:      toSfOrigin(caseInput.origin))      if (caseInput.origin != null),
  (AccountId:   caseInput.accountId) if (caseInput.accountId != null),
  (ContactId:   caseInput.contactId) if (caseInput.contactId != null)
}

/**
 * Canonical CasePatch + target id -> Salesforce Case field map for an update.
 * JSON Merge Patch semantics: only present fields are sent, plus the Id that
 * Salesforce needs to identify the record.
 */
fun toSfUpdate(patch, caseId) = {
  Id: caseId,
  (Subject:     patch.subject)     if (patch.subject != null),
  (Description: patch.description) if (patch.description != null),
  (Status:      toSfStatus(patch.status))    if (patch.status != null),
  (Priority:    toSfPriority(patch.priority)) if (patch.priority != null),
  (Origin:      toSfOrigin(patch.origin))     if (patch.origin != null),
  (AccountId:   patch.accountId) if (patch.accountId != null),
  (ContactId:   patch.contactId) if (patch.contactId != null)
}
