#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
destination="${1:-$root/extensions/pig-litter/dist/pig-litter}"
if [[ $# -gt 1 ]]; then
  printf 'usage: %s [DESTINATION]\n' "$0" >&2
  exit 2
fi
mkdir -p "$(dirname "$destination")"
directory="$(cd "$(dirname "$destination")" && pwd -P)"
temporary="$(mktemp "$directory/.pig-litter.XXXXXXXX")"
trap 'rm -f "$temporary"' EXIT
GOWORK=off go -C "$root/scripts" build -mod=readonly -trimpath -buildvcs=false -o "$temporary" ./cmd/pig-litter
mv "$temporary" "$directory/$(basename "$destination")"
