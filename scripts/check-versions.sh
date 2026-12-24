#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

client_package_version="$(
    sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$repo_root/client/package.json" | head -n 1
)"
client_cli_version="$(
    sed -n 's/^export const CLI_VERSION = "\([^"]*\)";$/\1/p' "$repo_root/client/src/version.ts" | head -n 1
)"
server_version="$(
    sed -n 's/^PROXC_VERSION="\([^"]*\)"$/\1/p' "$repo_root/server/install.sh" | head -n 1
)"

if [[ -z "$client_package_version" || -z "$client_cli_version" || -z "$server_version" ]]; then
    echo "Failed to read one or more PROXC versions." >&2
    exit 1
fi

if [[ "$client_package_version" != "$client_cli_version" ]]; then
    echo "Client package version ($client_package_version) does not match CLI version ($client_cli_version)." >&2
    exit 1
fi

if [[ "$client_package_version" != "$server_version" ]]; then
    echo "Client package version ($client_package_version) does not match server version ($server_version)." >&2
    exit 1
fi
