#!/usr/bin/env bash
# Show the state of the lab: VMs, vCPU usage, and anything that may still bill for compute.
# Read-only: changes nothing in Azure.
# Usage: scripts/lab-status.sh
set -euo pipefail

SUBSCRIPTION="Samir"
RESOURCE_GROUP="rg-splunklab-gwc"
LOCATION="germanywestcentral"
PROJECT="splunk-lab"

for tool in az jq column; do
  command -v "$tool" >/dev/null || { echo "ERROR: '$tool' is not installed" >&2; exit 1; }
done

echo "Reading lab state (read-only): VMs tagged project=$PROJECT, vCPU usage in $LOCATION"
echo

# One call for all VMs; -d adds the power state. Everything below filters this copy.
all_vms=$(az vm list -d --subscription "$SUBSCRIPTION" -o json)
lab_vms=$(jq --arg project "$PROJECT" \
  '[.[] | select(.tags.project == $project)] | sort_by(.name)' <<<"$all_vms")

echo "== Lab VMs =="
if [[ $(jq 'length' <<<"$lab_vms") -eq 0 ]]; then
  echo "(none found)"
else
  jq -r '["NAME", "ROLE", "SIZE", "STATE"],
         (.[] | [.name, .tags.role // "-", .hardwareProfile.vmSize, .powerState // "unknown"])
         | @tsv' <<<"$lab_vms" | column -t -s $'\t'
fi
echo

echo "== vCPU usage ($LOCATION; deallocated VMs still count) =="
# currentValue is a string in this output, so compare it with '0' as text.
az vm list-usage --location "$LOCATION" --subscription "$SUBSCRIPTION" \
  --query "[?currentValue!='0' && contains(localName, 'vCPUs')].{Name:localName, Used:currentValue, Limit:limit}" \
  -o table
echo

echo "== Checks =="
# Each check prints one line per problem. Plain assignments, so 'set -e' stops on a jq error.

# No match could mean a wrong tag or subscription, so it must not look like "all clear".
none_found=$(jq -r --arg project "$PROJECT" \
  'if length == 0 then "WARN  no VM has the tag project=\($project)" else empty end' <<<"$lab_vms")

# Only "VM deallocated" is free of compute charges, so every other state gets a warning.
not_deallocated=$(jq -r '.[] | select(.powerState != "VM deallocated")
  | "WARN  \(.name) is \"\(.powerState // "unknown")\": not deallocated, compute may be billing"' <<<"$lab_vms")

# VMs in the lab RG that the tag filter misses. Azure may return the RG name in capitals.
untagged=$(jq -r --arg rg "$RESOURCE_GROUP" --arg project "$PROJECT" \
  '.[] | select((.resourceGroup | ascii_downcase) == $rg and .tags.project != $project)
  | "WARN  \(.name) is in \($rg) without project=\($project): the lab scripts skip it"' <<<"$all_vms")

if [[ -z "$none_found$not_deallocated$untagged" ]]; then
  echo "OK    every lab VM is deallocated and tagged"
else
  for warning in "$none_found" "$not_deallocated" "$untagged"; do
    [[ -z "$warning" ]] || echo "$warning"
  done
fi
