#!/usr/bin/env bash
# Registers this node in the established cluster (join) or removes it (leave).
# The root password is produced at run time by the sourced shell file (aws-secret-manager template).
set -euo pipefail

ACTION="$${1:-join}"
SEED_HOSTS="${join(" ", seed_hosts)}"
SELF_HOST="${self_host}"
NODE_KIND="${node_kind}"
HEARTBEAT_PORT=9050

. ${root_password.shell_source}
ROOT_PW="$${${root_password.variable_name}}"

established_peer() {
  local p body
  for p in $SEED_HOSTS; do
    body="$(curl -fsS -m 3 "http://$p:8030/api/bootstrap" 2>/dev/null || true)"
    case "$body" in
      *'"status":"OK"'*) echo "$p"; return 0 ;;
    esac
  done
  return 1
}

sql() {
  MYSQL_PWD="$ROOT_PW" mysql -h"$1" -P9030 -uroot --ssl --connect-timeout=5 -N -e "$2"
}

registered() {
  sql "$1" "SHOW $${NODE_KIND}S" | awk -v h="$SELF_HOST" '$2 == h { found = 1 } END { exit !found }'
}

case "$ACTION" in
  join)
    for _ in $(seq 1 120); do
      if peer="$(established_peer)"; then
        if registered "$peer" 2>/dev/null; then
          echo "cluster-membership: $SELF_HOST already registered as $NODE_KIND (via $peer)"
          exit 0
        fi
        if sql "$peer" "ALTER SYSTEM ADD $NODE_KIND '$SELF_HOST:$HEARTBEAT_PORT'" 2>&1; then
          echo "cluster-membership: $SELF_HOST added as $NODE_KIND (via $peer)"
          exit 0
        fi
      fi
      sleep 5
    done
    echo "cluster-membership: giving up, no established frontend accepted the registration of $SELF_HOST" >&2
    exit 1
    ;;
  leave)
    for _ in $(seq 1 6); do
      if peer="$(established_peer)"; then
        if sql "$peer" "ALTER SYSTEM DROP $NODE_KIND '$SELF_HOST:$HEARTBEAT_PORT'" 2>&1; then
          echo "cluster-membership: $SELF_HOST removed as $NODE_KIND (via $peer)"
        else
          echo "cluster-membership: $SELF_HOST not removed (already absent or frontend refused), continuing" >&2
        fi
        exit 0
      fi
      sleep 5
    done
    echo "cluster-membership: no established frontend reachable, $SELF_HOST stays registered" >&2
    exit 0
    ;;
  *)
    echo "usage: $0 join|leave" >&2
    exit 2
    ;;
esac
