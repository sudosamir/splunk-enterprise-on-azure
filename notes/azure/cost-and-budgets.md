# Cost and budgets

> Verified on: Azure (Germany West Central), 2026-11-21 · Status: Draft

## What it is
- What keeps billing in Azure, and how a Cost Management **budget** warns you when spend runs away.

## Why it matters
- "Deallocated" doesn't mean "free": disks and public IPs keep billing.
- A budget is the safety net for something left running, but it is **late and alert-only**.

## How
What bills when:
| Resource | Bills |
|---|---|
| VM compute | Running **and Stopped (allocated)**; not when **Deallocated** |
| Managed disks | While they exist |
| Standard static public IP | While it exists, attached or not (~$3.65/month) |
| NAT gateway | From creation, while it exists (~$33/month + its IP + $0.045/GB) |
| RG, VNet, subnets, NSGs, budgets | Free |

Our budget `budget-splunklab-monthly`: subscription scope (no filter), €50/month, alerts at 50/80/100 % actual and
100 % forecast, email only, expires 2028-10-31. Path: Subscriptions › Samir › Cost Management › Budgets.

| Alert type | Measures | Fires when |
|---|---|---|
| **Actual** | Spend already recorded this month | Recorded spend crosses the threshold: confirms damage |
| **Forecasted** | Projected end-of-month total at the current rate | The projection crosses the threshold: early warning |

```bash
# laptop (WSL), read-only: anything not deallocated?
az vm list -d --subscription "Samir" --query "[?powerState!='VM deallocated'].{name:name, state:powerState}" -o table

# laptop (WSL), MUTATING (needs Samir's OK): stop compute billing
az vm deallocate -g rg-splunklab-gwc -n <vm-name> --subscription "Samir"

# laptop (WSL), read-only: public Azure price list (no login)
curl -sG https://prices.azure.com/api/retail/prices \
  --data-urlencode "\$filter=armRegionName eq 'germanywestcentral' and serviceName eq 'Virtual Network' and contains(productName, 'IP Addresses')" \
  | jq -r '.Items[]|[.skuName,.meterName,.type,.retailPrice]|@tsv'
```

## Gotchas
- An OS shutdown from inside the VM = **Stopped (allocated) = still billed**. Use the portal *Stop* button or `az vm deallocate`.
- Budgets **never stop anything**. Cost data lags 8–24 h, and budgets are evaluated every 24 h.
- Sponsorship, Azure for Students and classic CSP subscriptions have **no Cost Management**. Ours (Plan: Azure Plan) works.
- The global Cost Management page may open at the **Tenant Root Group** scope. Start from the subscription instead.
- After the budget's **expiration date**, alerts stop silently.
- Deallocated VMs still count toward the **vCPU quota** (ISS-004).
- Auto-shutdown: the doc doesn't say it deallocates. TODO (phase 1): test on `gw-01`, check for "Stopped (deallocated)".
- Real example (Nov 2026 bill): two leftover public IPs from old VMs cost ~€2.19 each while they existed.

## Verify / troubleshoot
- Subscriptions › Samir › Overview › "Costs by resource" (which resource costs what).
- Subscriptions › Samir › Cost Management › Cost analysis (check the scope says **Samir**).

## Official docs
- VM states and billing: <https://learn.microsoft.com/en-us/azure/virtual-machines/states-billing>
- Create and manage budgets: <https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets>
- Understand Cost Management data (supported offers): <https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/understand-cost-mgt-data>
- NAT gateway pricing: <https://azure.microsoft.com/en-us/pricing/details/azure-nat-gateway/>
- IP address pricing: <https://azure.microsoft.com/en-us/pricing/details/ip-addresses/>

## Related
- [`outbound-and-private-subnets.md`](outbound-and-private-subnets.md), [`docs/azure-environment.md`](../../docs/azure-environment.md),
  [build log entry 1](../../infra/azure/portal-build-log.md)
- ADR-004, ADR-023 · ISS-004 · SPLK-1003: none (Azure foundations)
