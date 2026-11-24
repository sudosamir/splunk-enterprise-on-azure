#!/usr/bin/env bash
# Deallocate every lab VM (tag project=splunk-lab), gateway last, then prove that none is left running.
# MUTATING: deallocates VMs (stops compute billing; disks and public IPs still bill). Asks first.
# Uses 'az vm deallocate', never 'az vm stop': a stopped VM still bills (ADR-027).
# Usage: scripts/lab-stop.sh [--dry-run]
set -euo pipefail

SUBSCRIPTION="Samir"
RESOURCE_GROUP="rg-splunklab-gwc"
PROJECT="splunk-lab"
GATEWAY_ROLE="gateway"
WAIT_SECONDS="${LAB_WAIT_SECONDS:-600}"
POLL_SECONDS="${LAB_POLL_SECONDS:-15}"

dry_run=false
case "${1:-}" in
  "") ;;
  --dry-run) dry_run=true ;;
  *) echo "Usage: $0 [--dry-run]" >&2; exit 2 ;;
esac

for tool in az jq; do
  command -v "$tool" >/dev/null || { echo "ERROR: '$tool' is not installed" >&2; exit 1; }
done

read_vms() { az vm list -d --subscription "$SUBSCRIPTION" -o json; }

# --- Read the state and sort: gateway last (false sorts before true), then by name ---
all_vms=$(read_vms)
rows=$(jq -r --arg project "$PROJECT" --arg gw "$GATEWAY_ROLE" '
  [.[] | select(.tags.project == $project)]
  | sort_by((.tags.role == $gw), .name)
  | .[] | [.name, .resourceGroup, .tags.role // "-", .powerState // "unknown"] | @tsv' <<<"$all_vms")
[[ -n "$rows" ]] || { echo "ERROR: no VM has the tag project=$PROJECT" >&2; exit 1; }

# --- Print the plan ---
echo "Plan:"
to_stop=0
while IFS=$'\t' read -r name _ vm_role state; do
  if [[ "$state" == "VM deallocated" ]]; then
    echo "  nothing to do $name ($vm_role): already deallocated"
  else
    echo "  deallocate    $name ($vm_role): $state"
    to_stop=$((to_stop + 1))
  fi
done <<<"$rows"

if $dry_run; then
  echo "Dry run: nothing was deallocated."
  exit 0
fi

if [[ $to_stop -gt 0 ]]; then
  read -r -p "Deallocate $to_stop VM(s)? Type yes: " answer || answer=""
  [[ "$answer" == "yes" ]] || { echo "Cancelled, nothing was deallocated."; exit 1; }
fi

# --- Everything except the gateway: send all requests, then wait until they are all down ---
while IFS=$'\t' read -r name rg vm_role state; do
  [[ "$vm_role" != "$GATEWAY_ROLE" && "$state" != "VM deallocated" ]] || continue
  echo "Deallocating $name ..."
  az vm deallocate -g "$rg" -n "$name" --subscription "$SUBSCRIPTION" --no-wait -o none </dev/null \
    || echo "WARN  the deallocate request for $name failed" >&2
done <<<"$rows"

others_down() {
  local vms
  vms=$(read_vms) || return 1
  jq -e --arg project "$PROJECT" --arg gw "$GATEWAY_ROLE" '
    all(.[] | select(.tags.project == $project and .tags.role != $gw); .powerState == "VM deallocated")
    ' <<<"$vms" >/dev/null
}
deadline=$((SECONDS + WAIT_SECONDS))
until others_down; do
  if [[ $SECONDS -ge $deadline ]]; then
    echo "ERROR: not every VM is deallocated after ${WAIT_SECONDS}s. The gateway was left alone, so you keep access:" >&2
    echo "check scripts/lab-status.sh" >&2
    exit 1
  fi
  sleep "$POLL_SECONDS"
done

# --- Gateway last: this ends SSH and DNS access to the lab ---
while IFS=$'\t' read -r name rg vm_role state; do
  [[ "$vm_role" == "$GATEWAY_ROLE" && "$state" != "VM deallocated" ]] || continue
  echo "Deallocating $name (gateway) ..."
  az vm deallocate -g "$rg" -n "$name" --subscription "$SUBSCRIPTION" -o none </dev/null
done <<<"$rows"

# --- Proof: read the state again; tagged VMs, plus anything untagged in the lab RG ---
echo
echo "Final state:"
final=$(read_vms)
jq -r --arg project "$PROJECT" --arg rg "$RESOURCE_GROUP" '
  [.[] | select(.tags.project == $project or (.resourceGroup | ascii_downcase) == $rg)] | sort_by(.name)
  | .[] | "  \(.name): \(.powerState // "unknown")\(if .tags.project == $project then "" else " (NOT TAGGED)" end)"' <<<"$final"
left=$(jq --arg project "$PROJECT" --arg rg "$RESOURCE_GROUP" '
  [.[] | select(.tags.project == $project or (.resourceGroup | ascii_downcase) == $rg)
       | select(.powerState != "VM deallocated")] | length' <<<"$final")

if [[ "$left" -eq 0 ]]; then
  echo "OK    0 lab VMs left running"
else
  echo "ERROR: $left VM(s) are not deallocated and may still bill" >&2
  exit 1
fi
