# Azure portal build log

Every setting chosen in the Azure portal, step by step, in the order we built it. This is the **spec for the
Terraform rebuild** in Phase 6 ([ADR-010](../../docs/decisions.md#adr-010-infrastructure-method-portal-first-then-terraform)),
so record *all* non-default choices and the defaults we consciously accepted.

Rules:
- Before each step, check that the Subscription filter shows **Samir**.
- No IDs, no public IPs (write `<redacted>`).
- Note which blade and tab each setting is on, so it can be found again.

## Entry format
```
### <n>. <Resource>: <name>
- Date: YYYY-MM-DD · Phase: N · Related ADR: ADR-0XX
- Blade / path: Portal › ... › Create
| Tab | Setting | Value | Why / default? |
|---|---|---|---|
- Verification: <az ... show --subscription "Samir" ... output summary>
- Terraform resource: azurerm_<type> (TODO (phase 6))
```

## Log
TODO (phase 1). Planned order:
1. Budget + alert (Cost Management): check access first
2. Resource group `rg-splunklab-gwc` (after ADR-022 is confirmed)
3. VNet `vnet-splunklab-gwc` + subnets (note the *private subnet* / default outbound setting)
4. NSGs per subnet + rules + subnet associations
5. Outbound internet method (per the Phase 1 ADR)
6. `gw-01`: image URN (official Rocky 9, publisher `resf`, Gen2), size, NIC/static IP, tags, auto-shutdown
