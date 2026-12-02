#!/usr/bin/env bash
set -euo pipefail

registration_only=false
evidence_dir=""
usage() {
  printf 'usage: %s [--registration-only [--evidence-dir DIR]]\n' "$0" >&2
  exit 2
}
case "$#" in
  0) ;;
  1)
    [[ "$1" == --registration-only ]] || usage
    registration_only=true
    ;;
  3)
    [[ "$1" == --registration-only && "$2" == --evidence-dir && -n "$3" ]] || usage
    registration_only=true
    mkdir -p "$3"
    evidence_dir="$(cd "$3" && pwd -P)"
    ;;
  *) usage ;;
esac

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for command in pig go jq; do
  command -v "$command" >/dev/null || { printf 'required command is missing: %s\n' "$command" >&2; exit 1; }
done

pig_identity="$(pig version)"
if ! printf '%s\n' "$pig_identity" | grep -Fxq 'pig: 0.8.0' ||
   ! printf '%s\n' "$pig_identity" | grep -Fxq 'build: 73585394f40cde45fd40889db265179ac3c2af99'; then
  printf 'expected released PiG 0.8.0, got:\n%s\n' "$pig_identity" >&2
  exit 1
fi

scratch="$(mktemp -d)"
scratch="$(cd "$scratch" && pwd -P)"
rpc_pid=""
cleanup() {
  if [[ -n "${rpc_pid:-}" ]]; then
    kill "$rpc_pid" 2>/dev/null || true
    wait "$rpc_pid" || true
  fi
  rm -rf "$scratch"
}
trap cleanup EXIT
if [[ -z "$evidence_dir" ]]; then
  evidence_dir="$scratch/evidence"
  mkdir -p "$evidence_dir"
fi
printf '%s\n' "$pig_identity" > "$evidence_dir/pig-version.txt"
export GOWORK=off GOENV=off
unset PIG_SDK_GO_ROOT
if ! "$registration_only"; then
  bash "$root/scripts/test-pig-litter.sh"
fi

workspace="$scratch/workspace"
factory="$workspace/extensions/pig-litter"
agent_dir="$scratch/pig-home/agent"
mkdir -p "$factory" "$agent_dir" "$workspace/bin" "$scratch/config" "$scratch/cache"
cp "$root/extensions/pig-litter/"*.go "$root/extensions/pig-litter/go.mod" "$root/extensions/pig-litter/go.sum" "$factory/"
cp "$root/piglet.yaml" "$workspace/piglet.yaml"
bash "$root/scripts/build-pig-litter.sh" "$workspace/bin/pig-litter"
go -C "$root/scripts" build -mod=readonly -trimpath -buildvcs=false -o "$workspace/bin/registration-probe" ./cmd/registration-probe
go version -m "$workspace/bin/pig-litter" > "$evidence_dir/standalone-build-info.txt"
go version -m "$workspace/bin/registration-probe" > "$evidence_dir/probe-build-info.txt"

cd "$workspace"
export PIG_HOME="$scratch/pig-home" PIG_CODING_AGENT_DIR="$agent_dir"
export XDG_CONFIG_HOME="$scratch/config" XDG_CACHE_HOME="$scratch/cache"
export PIG_USE_PI_DIRS=0 PIG_OFFLINE=1 PI_OFFLINE=1 GOPROXY=off
for name in source standalone; do
  if [[ "$name" == source ]]; then
    artifact=./extensions/pig-litter
    language=go
    form=factory
  else
    artifact=./bin/pig-litter
    language=binary
    form=standalone
  fi
  report="$evidence_dir/$name-registration.json"
  if ! pig install --validate-only --json "$artifact" > "$report" 2> "$evidence_dir/$name-registration.stderr"; then
    cat "$report" "$evidence_dir/$name-registration.stderr" >&2
    exit 1
  fi
  if ! jq --exit-status --arg language "$language" --arg form "$form" '
    .valid == true and .registered == true and .name == "pig-litter"
    and .definition.language == $language and .definition.form == $form
    and (.tools // []) == []
    and ((.commands // []) | map(if type == "string" then . else .name end)) == ["pig-litter"]
    and ((.events // []) | length) == 0
  ' "$report" >/dev/null; then
    printf 'unexpected %s registration report:\n' "$name" >&2
    cat "$report" >&2
    exit 1
  fi
done

runner="$(find "$PIG_HOME/cache/cells/go" -type f -name runner -print -quit)"
if [[ -z "$runner" ]]; then
  printf 'stock PiG did not leave a compiled Go extension runner\n' >&2
  exit 1
fi
info="$evidence_dir/source-runner-info.txt"
go version -m "$runner" > "$info"
staged_sdk="$(awk -F '\t' '
  $2 == "dep" && $3 == "github.com/MichaelKinsy/PiG/extensions/sdk" && $4 == "v0.8.0" {
    if (getline && $2 == "=>") print $3
  }
' "$info")"
if [[ "$staged_sdk" != "$PIG_HOME/state/pigsdk/sdk-"* || ! -f "$staged_sdk/.pig-sdk-version" ]]; then
  printf 'source runner did not use the SDK staged by stock PiG\n' >&2
  exit 1
fi
module_sdk="$(go -C "$factory" list -m -f '{{.Dir}}' github.com/MichaelKinsy/PiG/extensions/sdk)"
(cd "$staged_sdk" && find . -type f ! -name .pig-sdk-version -print | LC_ALL=C sort) > "$evidence_dir/source-staged-sdk-files.txt"
while IFS= read -r path; do
  cmp "$staged_sdk/$path" "$module_sdk/$path"
done < "$evidence_dir/source-staged-sdk-files.txt"
cp "$staged_sdk/.pig-sdk-version" "$evidence_dir/source-staged-sdk-version.txt"
if command -v sha256sum >/dev/null; then
  sha256sum "$runner" > "$evidence_dir/source-runner.sha256"
else
  shasum -a 256 "$runner" > "$evidence_dir/source-runner.sha256"
fi

piglet_report="$evidence_dir/piglet-manifest.json"
pig piglet validate ./piglet.yaml --json --no-input > "$piglet_report"
jq --exit-status '
  .valid == true and .name == "pig-litter"
  and (.extensions | map(.name)) == ["pig-litter"]
  and (.errors | length) == 0
' "$piglet_report" >/dev/null

export PIG_LITTER_TOOLS_FILE="$evidence_dir/piglet-tools.json"
printf '%s\n' \
  '{"id":"commands","type":"get_commands"}' \
  '{"id":"extensions","type":"get_extensions"}' \
  '{"id":"status","type":"prompt","message":"/pig-litter"}' > "$evidence_dir/piglet-rpc-input.jsonl"
# Keep stdin open until the host replies to the asynchronous status command.
rpc_input="$scratch/rpc-input"
rpc_output="$scratch/rpc-output"
rpc_log="$evidence_dir/piglet-rpc.jsonl"
mkfifo "$rpc_input" "$rpc_output"
pig --piglet ./piglet.yaml -e ./bin/registration-probe --mode rpc --no-session < "$rpc_input" > "$rpc_output" 2> "$evidence_dir/piglet-rpc.stderr" &
rpc_pid=$!
exec 3>"$rpc_input" 4<"$rpc_output"
cat "$evidence_dir/piglet-rpc-input.jsonl" >&3
while IFS= read -r -t 60 line <&4; do
  printf '%s\n' "$line"
  if printf '%s\n' "$line" | jq -e '.id == "status" and .type == "response"' >/dev/null; then break; fi
done > "$rpc_log"
exec 3>&- 4<&-
wait "$rpc_pid"
rpc_pid=""
jq --exit-status --arg factory "$factory" '
  type == "array" and all(.[];
    .sourceInfo.path != $factory and (.name | test("^(litter_|team_)") | not)
  )
' "$PIG_LITTER_TOOLS_FILE" >/dev/null
jq --slurp --exit-status --arg factory "$factory" '
  any(.[]; .id == "commands" and .success == true and (
    [.data.commands[]? | select(.source == "extension" and .sourceInfo.path == $factory) | .name] == ["pig-litter"]
  )) and any(.[]; .id == "extensions" and .success == true and any(.data.paths[]?; . == $factory))
  and any(.[]; .id == "status" and .success == true and .data.disposition == "handled")
  and any(.[]; .type == "extension_ui_request" and .method == "notify"
    and .message == "Pig Litter is loaded. This build provides stock PiG registration only.")
' "$evidence_dir/piglet-rpc.jsonl" >/dev/null

for path in "$agent_dir/settings.json" "$workspace/.pig/settings.json"; do
  if [[ -e "$path" ]]; then printf 'validation wrote settings: %s\n' "$path" >&2; exit 1; fi
done
printf 'PiG 0.8.0 registered Pig Litter from source, as a standalone executable, and through the Piglet. Inventory contains /pig-litter and zero agent tools.\n'
