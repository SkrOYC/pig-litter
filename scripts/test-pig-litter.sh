#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
factory="$root/extensions/pig-litter"
tools="$root/scripts"
export GOWORK=off
for module in "$factory" "$tools"; do
  go -C "$module" test -mod=readonly ./...
  go -C "$module" test -mod=readonly -race ./...
  go -C "$module" vet -mod=readonly ./...
done
bash "$root/scripts/build-pig-litter.sh"
for command in tui-idle-observer registration-probe; do
  go -C "$tools" build -mod=readonly -o "$factory/dist/$command" "./cmd/$command"
done
