# Changelog

## v0.2.1

- Add optional `diagnostics_enabled` to allow a workspace created in the same plan.
- Preserve automatic diagnostics for existing known workspace IDs and the resource address.
- Reject enabled diagnostics with a missing or blank workspace ID.
- Add plan-only regression coverage, including a genuinely unknown workspace ID.
- No live deployment performed for this fix.
