#!/usr/bin/env bash
# Purpose : create one baseline NSG for a Splunk subnet (ADR-024) and associate it with the subnet.
#           Same settings as the portal-built nsg-mgmt / nsg-idx (infra/azure/portal-build-log.md, entry 4).
# Type    : MUTATING (creates an NSG, 3 inbound rules, updates the subnet). Cost: free.
#           Needs Samir's explicit OK before running (CLAUDE.md).
# Usage   : infra/azure/cli/nsg-baseline-create.sh <tier> <subnet-cidr> [--yes]
#           e.g. infra/azure/cli/nsg-baseline-create.sh search 10.10.3.0/24
# Expected: JSON for each create (suppressed with -o none), then the rule table and the subnet's NSG name.
# Tested  : az CLI 2.86.0 (flags checked with --help, ISS-002).
set -euo pipefail

SUB="Samir"
RG="rg-splunklab-gwc"
LOC="germanywestcentral"
VNET="vnet-splunklab-gwc"
GW_IP="10.10.5.10"   # gw-01, Tailscale SNAT source (ADR-024)

tier="${1:?usage: $0 <tier> <subnet-cidr> [--yes]}"
cidr="${2:?usage: $0 <tier> <subnet-cidr> [--yes]}"
nsg="nsg-${tier}"
subnet="snet-${tier}"

echo "Plan (subscription ${SUB}, ${RG}, ${LOC}):"
echo "  1. create ${nsg} with tags owner=samir project=splunk-lab env=lab role=network"
echo "  2. inbound 100  Allow-SSH-From-Gw   ${GW_IP} -> ${cidr}  TCP 22   Allow"
echo "  3. inbound 110  Allow-ICMP-From-Gw  ${GW_IP} -> ${cidr}  ICMP     Allow"
echo "  4. inbound 4000 Deny-VNet-Inbound   VirtualNetwork -> VirtualNetwork  Any  Deny"
echo "  5. associate ${nsg} with ${VNET}/${subnet}"
if [[ "${3:-}" != "--yes" ]]; then
  read -r -p "Proceed? [y/N] " ans
  [[ "${ans}" == "y" ]] || { echo "Aborted."; exit 1; }
fi

az network nsg create --subscription "$SUB" -g "$RG" -n "$nsg" -l "$LOC" \
  --tags owner=samir project=splunk-lab env=lab role=network -o none

az network nsg rule create --subscription "$SUB" -g "$RG" --nsg-name "$nsg" \
  -n Allow-SSH-From-Gw --priority 100 --direction Inbound --access Allow --protocol Tcp \
  --source-address-prefixes "$GW_IP" --source-port-ranges '*' \
  --destination-address-prefixes "$cidr" --destination-port-ranges 22 \
  --description "SSH from gw-01 (SNAT), ADR-024" -o none

az network nsg rule create --subscription "$SUB" -g "$RG" --nsg-name "$nsg" \
  -n Allow-ICMP-From-Gw --priority 110 --direction Inbound --access Allow --protocol Icmp \
  --source-address-prefixes "$GW_IP" --source-port-ranges '*' \
  --destination-address-prefixes "$cidr" --destination-port-ranges '*' \
  --description "Ping/traceroute from gw-01, ADR-024" -o none

az network nsg rule create --subscription "$SUB" -g "$RG" --nsg-name "$nsg" \
  -n Deny-VNet-Inbound --priority 4000 --direction Inbound --access Deny --protocol '*' \
  --source-address-prefixes VirtualNetwork --source-port-ranges '*' \
  --destination-address-prefixes VirtualNetwork --destination-port-ranges '*' \
  --description "Override AllowVnetInBound (ADR-024)" -o none

az network vnet subnet update --subscription "$SUB" -g "$RG" --vnet-name "$VNET" -n "$subnet" \
  --nsg "$nsg" -o none

echo "Result:"
az network nsg rule list --subscription "$SUB" -g "$RG" --nsg-name "$nsg" \
  --query "[].{name:name, pri:priority, src:sourceAddressPrefix, dst:destinationAddressPrefix, port:destinationPortRange, proto:protocol, access:access}" -o table
az network vnet subnet show --subscription "$SUB" -g "$RG" --vnet-name "$VNET" -n "$subnet" \
  --query "{subnet:name, defaultOutbound:defaultOutboundAccess, nsgAttached:networkSecurityGroup != null}" -o table
