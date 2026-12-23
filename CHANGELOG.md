# Changelog

## v0.2.2

- Preserve the deployment-owned `WEBSITE_ENABLE_SYNC_UPDATE_SITE` setting in pipeline-managed mode, alongside `WEBSITE_RUN_FROM_PACKAGE`.
- Keep all other application settings and the default Terraform-managed mode unchanged.
- Add an offline ownership-boundary check; no resource address or input changes.

## v0.2.1

- Add optional `diagnostics_enabled` to allow a workspace created in the same plan.
- Preserve automatic diagnostics for existing known workspace IDs and the resource address.
- Reject enabled diagnostics with a missing or blank workspace ID.
- Add plan-only regression coverage, including a genuinely unknown workspace ID.
- No live deployment performed for this fix.
