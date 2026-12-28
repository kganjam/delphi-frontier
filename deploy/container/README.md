# Running Delphi Frontier locally

The [v0.1.0 downloads](https://github.com/kganjam/delphi-frontier/releases/tag/v0.1.0)
support two uses. The preview displays the published site snapshot. The
local node starts a new PostgreSQL database, the web API and an HTTP MCP
reader. The downloads contain no operator database, bearer tokens or TLS
keys. Both bind to loopback. Use Docker Engine on Linux x86_64, Compose
v2, Bash, OpenSSL, curl and zstd. The images in the downloads work offline.

## Read the published snapshot

Download `delphi-frontier-preview-linux-amd64.tar.zst` and `SHA256SUMS`
to an empty directory, then run

```bash
set -eo pipefail
grep '  delphi-frontier-preview-linux-amd64.tar.zst$' SHA256SUMS | sha256sum -c -
zstd -dc delphi-frontier-preview-linux-amd64.tar.zst | docker load
docker run --rm --name frontier-preview --read-only --cap-drop=ALL \
  --security-opt no-new-privileges --tmpfs /tmp:rw,nosuid,nodev,size=16m,mode=1777 \
  --memory=64m --memory-swap=64m --pids-limit=24 -p 127.0.0.1:8080:8080 \
  delphi-frontier-preview:0.1.0
```

Open <http://127.0.0.1:8080/>. The Snapshot banner identifies the source
of the displayed records. There is no database behind the preview. Live
queries, calculators, contributions and MCP require a runtime. To compare
all published site files, download `SITE-SHA256SUMS` and run this in a
second terminal in the download directory.

```bash
docker exec -i -w /srv/frontier frontier-preview sha256sum -c - < SITE-SHA256SUMS
```

## Start an independent node

Download the local image bundle, launcher archive and `SHA256SUMS` together
in a new directory. Keep the launcher separate from any checkout as it
loads the matching release images.

```bash
set -eo pipefail
grep -E '  delphi-frontier-local-(linux-amd64.tar.zst|launcher.tar.gz)$' SHA256SUMS | sha256sum -c -
tar xzf delphi-frontier-local-launcher.tar.gz
bash local.sh import
bash local.sh up
curl -fsS http://127.0.0.1:8971/api/health
curl -fsS 'http://127.0.0.1:8971/api/catalog?limit=1'
```

Open <http://127.0.0.1:8971/>. A new node has an empty catalog. The site
assets still include the published static files. The MCP reader is at
`http://127.0.0.1:8971/mcp` and accepts Streamable HTTP POST. Keep the
loopback binding and port. The adapter trusts this host and port, uses
HTTP cookies suitable for local testing and has no public TLS termination.

`bash local.sh ps` shows container status. `bash local.sh down` stops the
project and keeps the PostgreSQL volume. The database and application
passwords are generated in `$XDG_STATE_HOME/delphi-frontier-local/node.env`
(default `~/.local/state/delphi-frontier-local/node.env`). Keep them private
and back them up with the database. Use the same account for subsequent
starts. One node uses the Compose project name `delphi-local`. The init
container exits normally after installing the schema and search indexes.

## Build from a checkout containing this directory

These commands use the files in the checkout and fetch base images and
Python wheels. Application dependencies are pinned in `requirements.txt`.
Transitive packages may change on a rebuild. Retain the release image
bundle to reproduce the published environment.

```bash
docker build -t delphi-frontier-preview:dev -f deploy/container/Dockerfile .
bash deploy/container/local.sh build
bash deploy/container/local.sh up
```

For the exact public runtime source of v0.1.0 use the tag and the two
image downloads. The build recipes landed separately. The local node is
for development and reading. It does not set up a production operator,
private credentials, discovery timers, ingestion or worker infrastructure.
See [the runtime guide](../../docs/runtime.md) for operator configuration.
