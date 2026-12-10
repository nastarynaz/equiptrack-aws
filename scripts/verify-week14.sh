#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ${1:-} != http://127.0.0.1:* || $# != 1 ]]; then
  echo 'Usage: bash scripts/verify-week14.sh http://127.0.0.1:8080' >&2
  exit 2
fi

base_url=${1%/}
response=$(mktemp)
baseline=$(mktemp)
record_id=
restore_stack=false
cleanup() {
  if [[ "$restore_stack" == true ]]; then
    docker compose up --detach --wait --wait-timeout 150 >&2 || true
  fi
  if [[ -n "$record_id" ]]; then
    curl -s --max-time 5 -X DELETE "$base_url/equipment/$record_id" >/dev/null || true
  fi
  rm -f "$response" "$baseline"
}
trap cleanup EXIT

request() {
  local expected=$1 method=$2 path=$3 actual
  local -a args=(--silent --show-error --max-time 15 --output "$response" --write-out '%{http_code}' --request "$method")
  if [[ $# == 4 ]]; then
    args+=(--header 'Content-Type: application/json' --data-binary "$4")
  fi
  actual=$(curl "${args[@]}" "$base_url$path")
  printf '%s %s HTTP %s (expected %s)\n' "$method" "$path" "$actual" "$expected"
  [[ "$actual" == "$expected" ]]
}

same_record() {
  python3 - "$baseline" "$response" <<'PY'
import json
import sys

with open(sys.argv[1]) as before, open(sys.argv[2]) as after:
    if json.load(before) != json.load(after):
        raise SystemExit("FAIL: record changed")
print("PASS: record UUID and payload unchanged")
PY
}

wait_for_health() {
  for attempt in {1..45}; do
    if curl --fail --silent --max-time 4 "$base_url/health" >/dev/null; then
      return 0
    fi
    sleep 2
  done
  echo 'FAIL: API did not become healthy' >&2
  return 1
}

check_ports() {
  python3 - "$@" <<'PY'
import json
import subprocess
import sys

for service, container, expected in zip(("frontend-service", "backend-service", "db"), sys.argv[1:], ("127.0.0.1", None, None)):
    raw = subprocess.check_output(["docker", "inspect", "--format", "{{json .HostConfig.PortBindings}}", container], text=True)
    ports = json.loads(raw) or {}
    if expected:
        bindings = ports.get("8080/tcp", [])
        if set(ports) != {"8080/tcp"} or not bindings or any(item["HostIp"] != expected for item in bindings):
            raise SystemExit(f"FAIL: {service} has unexpected host port bindings: {ports}")
    elif ports:
        raise SystemExit(f"FAIL: {service} has a published host port: {ports}")
    print(f"PASS: {service} port bindings {json.dumps(ports)}")
PY
}

printf 'UTC started %s\n' "$(date -u +%FT%TZ)"
wait_for_health
request 200 GET /health
cat "$response"
printf '\n'
bash scripts/smoke-test.sh "$base_url"

printf '\nSECURITY\n'
request 400 POST /equipment '{"name":'
request 400 GET /equipment/not-a-uuid
check_ports "$(docker compose ps -q frontend-service)" "$(docker compose ps -q backend-service)" "$(docker compose ps -q db)"

printf '\nPERSISTENCE\n'
request 201 POST /equipment '{"name":"Week 14 test monitor","category":"Demo","quantity":2,"condition":"Good"}'
record_id=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["equipment_id"])' "$response")
request 200 GET "/equipment/$record_id"
cp "$response" "$baseline"
volume_before=$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/var/lib/mysql"}}{{.Name}}{{end}}{{end}}' "$(docker compose ps -q db)")
[[ -n "$volume_before" ]]
restore_stack=true
docker compose down
docker compose up --detach --wait --wait-timeout 150
wait_for_health
volume_after=$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/var/lib/mysql"}}{{.Name}}{{end}}{{end}}' "$(docker compose ps -q db)")
[[ "$volume_before" == "$volume_after" ]]
printf 'PASS: MySQL reused volume %s\n' "$volume_after"
request 200 GET "/equipment/$record_id"
same_record

printf '\nFAILURE AND RECOVERY\n'
request 200 GET /health
docker compose stop db
request 500 GET /health
cat "$response"
printf '\n'
docker compose start db
wait_for_health
restore_stack=false
request 200 GET /health
request 200 GET "/equipment/$record_id"
same_record
request 204 DELETE "/equipment/$record_id"
record_id=
printf 'UTC finished %s\n' "$(date -u +%FT%TZ)"
