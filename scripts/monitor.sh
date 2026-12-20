#!/usr/bin/env bash
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_FILE="${LOG_FILE:-$SCRIPT_DIR/../logs/monitor.log}"
HEALTH_URL="${HEALTH_URL:-http://localhost/health}"
DISK_MAX=${DISK_MAX:-80}; MEM_MAX=${MEM_MAX:-80}; CPU_MAX=${CPU_MAX:-80}
mkdir -p "$(dirname "$LOG_FILE")"
WARN=0

log() { echo "$(date '+%F %T') [$1] $2" | tee -a "$LOG_FILE"; }
check() {
  if [ "$2" -ge "$3" ]; then log WARN "$1 at ${2}% (threshold ${3}%)"; WARN=1
  else log OK "$1 at ${2}%"; fi
}

disk=$(df / --output=pcent | tail -1 | tr -dc '0-9')
mem=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
cpu=$(vmstat 1 2 | tail -1 | awk '{print 100-$15}')

check "Disk" "$disk" "$DISK_MAX"
check "Memory" "$mem" "$MEM_MAX"
check "CPU" "$cpu" "$CPU_MAX"

code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$HEALTH_URL" || true)
if [ "$code" = "200" ]; then log OK "App /health returned 200"
else log WARN "App /health returned '${code:-no response}'"; WARN=1; fi

exit $WARN
