#!/usr/bin/env bash
# Start lab VMs (tag project=splunk-lab), gateway first, then run the ADR-034 check on each.
# MUTATING: starting a VM costs money. Asks for confirmation unless there is nothing to start.
# Usage: scripts/lab-start.sh [--dry-run] [--role ROLE]
set -euo pipefail

SUBSCRIPTION="Samir"
PROJECT="splunk-lab"
GATEWAY_ROLE="gateway"
WAIT_SECONDS="${LAB_WAIT_SECONDS:-300}"   # how long to wait for the agent, and then for SSH
POLL_SECONDS="${LAB_POLL_SECONDS:-10}"

dry_run=false
role=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=true ;;
    --role) role="${2:?--role needs a value}"; shift ;;
    *) echo "Usage: $0 [--dry-run] [--role ROLE]" >&2; exit 2 ;;
  esac
  shift
done

for tool in az jq ssh; do
  command -v "$tool" >/dev/null || { echo "ERROR: '$tool' is not installed" >&2; exit 1; }
done

# --- Read the state and sort: gateway first (false sorts before true), then by name ---
all_vms=$(az vm list -d --subscription "$SUBSCRIPTION" -o json)
rows=$(jq -r --arg project "$PROJECT" --arg role "$role" --arg gw "$GATEWAY_ROLE" '
  [.[] | select(.tags.project == $project) | select($role == "" or .tags.role == $role)]
  | sort_by((.tags.role != $gw), .name)
  | .[] | [.name, .resourceGroup, .tags.role // "-", .powerState // "unknown"] | @tsv' <<<"$all_vms")
[[ -n "$rows" ]] || { echo "ERROR: no VM matches project=$PROJECT${role:+ role=$role}" >&2; exit 1; }

# Without the gateway there is no SSH path to the other VMs, so their checks can't work.
gateway_up=$(jq -r --arg project "$PROJECT" --arg gw "$GATEWAY_ROLE" '
  any(.[]; .tags.project == $project and .tags.role == $gw and .powerState == "VM running")' <<<"$all_vms")
if [[ -n "$role" && "$role" != "$GATEWAY_ROLE" && "$gateway_up" != true ]]; then
  echo "ERROR: the gateway is not running; start it first: $0 --role $GATEWAY_ROLE" >&2
  exit 1
fi

# --- Print the plan ---
echo "Plan:"
to_start=0
while IFS=$'\t' read -r name _ vm_role state; do
  if [[ "$state" == "VM running" ]]; then
    echo "  check only    $name ($vm_role): already running"
  else
    echo "  start + check $name ($vm_role): $state"
    to_start=$((to_start + 1))
  fi
done <<<"$rows"

if $dry_run; then
  echo "Dry run: nothing was started or checked."
  exit 0
fi
if [[ $to_start -gt 0 ]]; then
  read -r -p "Start $to_start VM(s)? They bill for compute until deallocated. Type yes: " answer || answer=""
  [[ "$answer" == "yes" ]] || { echo "Cancelled, nothing was started."; exit 1; }
fi

# --- Checks ---
# Run a command until it succeeds or WAIT_SECONDS have passed.
retry() {
  local deadline=$((SECONDS + WAIT_SECONDS))
  until "$@"; do
    [[ $SECONDS -lt $deadline ]] || return 1
    sleep "$POLL_SECONDS"
  done
}

agent_ready() {   # $1 = VM name, $2 = resource group
  [[ "$(az vm get-instance-view -g "$2" -n "$1" --subscription "$SUBSCRIPTION" \
    --query "instanceView.vmAgent.statuses[0].displayStatus" -o tsv 2>/dev/null)" == "Ready" ]]
}

# BatchMode: never ask for a password. -n: don't read this script's input.
remote() {        # $1 = VM name (a Host entry in ~/.ssh/config), $2 = command
  ssh -n -o BatchMode=yes -o ConnectTimeout=10 "$1" "$2"
}
ssh_up() { remote "$1" true 2>/dev/null; }

# ADR-034: the VF (eth1) is marked NM_UNMANAGED=1 and has no IP address.
VF_CHECK='udevadm info /sys/class/net/eth1 | grep -qx "E: NM_UNMANAGED=1" && ! ip addr show dev eth1 | grep -q inet'

check_vm() {      # $1 = VM name, $2 = resource group
  retry agent_ready "$1" "$2" || { echo "FAIL  $1: VM agent not Ready after ${WAIT_SECONDS}s"; return 1; }
  retry ssh_up "$1"           || { echo "FAIL  $1: no SSH after ${WAIT_SECONDS}s"; return 1; }
  remote "$1" "$VF_CHECK"     || { echo "FAIL  $1: ADR-034 check (eth1 has an IP, or NM_UNMANAGED=1 is missing)"; return 1; }
  echo "OK    $1: agent Ready, SSH works, eth1 unmanaged and without IP"
}

# --- Gateway: start, check, and stop here if it fails ---
while IFS=$'\t' read -r name rg vm_role state; do
  [[ "$vm_role" == "$GATEWAY_ROLE" ]] || continue
  if [[ "$state" != "VM running" ]]; then
    echo "Starting $name ..."
    az vm start -g "$rg" -n "$name" --subscription "$SUBSCRIPTION" -o none </dev/null
  fi
  check_vm "$name" "$rg" </dev/null || { echo "Stopping: fix the gateway before starting the rest." >&2; exit 1; }
done <<<"$rows"

# --- The rest: start all without waiting, then check each ---
while IFS=$'\t' read -r name rg vm_role state; do
  [[ "$vm_role" != "$GATEWAY_ROLE" && "$state" != "VM running" ]] || continue
  echo "Starting $name ..."
  az vm start -g "$rg" -n "$name" --subscription "$SUBSCRIPTION" --no-wait -o none </dev/null
done <<<"$rows"

failures=0
while IFS=$'\t' read -r name rg vm_role _; do
  [[ "$vm_role" != "$GATEWAY_ROLE" ]] || continue
  check_vm "$name" "$rg" </dev/null || failures=$((failures + 1))
done <<<"$rows"

[[ $failures -eq 0 ]] || { echo "$failures VM(s) failed the checks" >&2; exit 1; }
