# Terraform (Phase 6)

TODO (phase 6): rebuild the whole lab with Terraform (`azurerm` provider), using
[`../azure/portal-build-log.md`](../azure/portal-build-log.md) as the spec.

Rules decided up front:
- **Never commit state** (`*.tfstate*`) or real variable files (`*.tfvars`). Commit `*.tfvars.example` and
  `.terraform.lock.hcl` only (enforced by `.gitignore`).
- Set `default_outbound_access_enabled` / `defaultOutboundAccess` explicitly on subnets. Don't rely on API-version defaults.
- Subscription comes from a variable or the environment, never hard-coded.
- Same names and tags as ADR-022; select-by-tag scripts must keep working.
- Plan output can contain IDs: don't paste it into docs unredacted.
