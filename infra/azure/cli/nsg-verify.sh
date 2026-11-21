#!/usr/bin/env bash
# Purpose : show the custom rules of every lab NSG, their tags, and which NSG each subnet has (ADR-024).
# Type    : READ-ONLY.
# Usage   : infra/azure/cli/nsg-verify.sh
# Expected: nsg-access with 2 rules; nsg-mgmt/idx/search/ingest with 3 rules each (own subnet CIDR);
#           every NSG with owner/project/env/role filled and keys = 5 (incl. created-on; an empty column means a
#           missing or misspelled key, see ISS-010); every subnet "False" (private) with its own NSG.
#           The sed strips resource ID paths, so no subscription ID is printed.
# Tested  : az CLI 2.86.0.
set -euo pipefail

SUB="Samir"
RG="rg-splunklab-gwc"
VNET="vnet-splunklab-gwc"

for n in nsg-access nsg-mgmt nsg-idx nsg-search nsg-ingest; do
  echo "== $n"
  az network nsg rule list -g "$RG" --nsg-name "$n" --subscription "$SUB" \
    --query "[].{name:name, pri:priority, src:sourceAddressPrefix, dst:destinationAddressPrefix, port:destinationPortRange, proto:protocol, access:access}" -o table
done

echo "== tags"
az network nsg list -g "$RG" --subscription "$SUB" \
  --query "[].{name:name, owner:tags.owner, project:tags.project, env:tags.env, role:tags.role, keys:length(keys(tags))}" -o table

echo "== subnets (name, private=False, NSG)"
az network vnet subnet list -g "$RG" --vnet-name "$VNET" --subscription "$SUB" \
  --query "[].[name, defaultOutboundAccess, networkSecurityGroup.id]" -o tsv | sed 's#\t/.*/#\t#'
