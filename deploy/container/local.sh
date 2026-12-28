#!/usr/bin/env bash
# Developer-only node with a new PostgreSQL volume. No production credentials.
set -euo pipefail
umask 077
dir=$(cd "$(dirname "$0")" && pwd)
cd "$dir"
state=${XDG_STATE_HOME:-$HOME/.local/state}/delphi-frontier-local
mkdir -p "$state"
if [[ ! -f $state/node.env ]]; then
  (
    set -Ce
    { printf 'DB_PASSWORD=%s\n' "$(openssl rand -hex 32)"
      printf 'NODE_PASSWORD=%s\n' "$(openssl rand -hex 32)"
    } > "$state/node.env"
  )
fi
unset DB_PASSWORD NODE_PASSWORD LOCAL_PG LOCAL_NGINX
pull=()
archive=delphi-frontier-local-linux-amd64.tar.zst
if [[ -f IMAGES ]]; then
  [[ $(wc -l < IMAGES) -eq 3 ]]
  export LOCAL_PG=delphi-frontier-local/postgres:16bc17c64a57
  export LOCAL_NGINX=delphi-frontier-local/nginx:83cc137be609
  pull=(--pull never)
fi
case "${1:-up}" in
  build) docker build -f "$dir/runtime.Dockerfile" -t delphi-frontier-node:0.1.0 "$dir/../.." ;;
  import)
    [[ -f $archive && -s IMAGES ]]
    while read -r id name; do
      [[ $id =~ ^sha256:[0-9a-f]{64}$ && $name == delphi-frontier-* ]]
      if old=$(docker image inspect -f '{{.Id}}' "$name" 2>/dev/null); then
        [[ $old == "$id" ]] || { echo "Tag conflict for $name" >&2; exit 1; }
      fi
    done < IMAGES
    zstd -dc "$archive" | docker image load
    while read -r id name; do
      [[ $(docker image inspect -f '{{.Id}}' "$name") == "$id" ]]
    done < IMAGES
    ;;
  up)
    docker compose --env-file "$state/node.env" -f compose.yaml up --no-build "${pull[@]}" --wait --wait-timeout 240 -d
    curl -fsS http://127.0.0.1:8971/api/health
    printf '\nOpen http://127.0.0.1:8971/\n'
    ;;
  down|ps) docker compose --env-file "$state/node.env" -f compose.yaml "$1" ;;
  *) echo 'usage: local.sh build|import|up|down|ps' >&2; exit 2 ;;
esac
