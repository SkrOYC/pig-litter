#!/usr/bin/env bash
set -Eeuo pipefail

fail_check() {
  printf 'verification check failed at line %s\n' "$1" >&2
  exit 1
}

if [[ $# -lt 4 || ( $# -gt 4 && ( "$5" != -- || $# -eq 5 ) ) ]]; then
  printf 'usage: %s CANDIDATE_SHA GOOS GOARCH EVIDENCE_DIR [-- COMMAND [ARG...]]\n' "$0" >&2
  exit 2
fi

candidate_sha="$1"
expected_os="$2"
expected_arch="$3"
evidence_dir="$4"
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
shift 4
if [[ $# -gt 0 ]]; then shift; fi
mkdir -p "$evidence_dir"
evidence_dir="$(cd "$evidence_dir" && pwd -P)"
scratch_dir=
build_dir=

finish() {
  result_code=$?
  cleanup_failed=0
  trap - EXIT ERR
  if [[ -n "${build_dir:-}" && -d "$build_dir/go-mod" ]]; then
    if ! GOMODCACHE="$build_dir/go-mod" GOTOOLCHAIN=local GOENV=off GOFLAGS= GOWORK=off go clean -modcache; then
      printf 'failed to clean temporary Go module cache: %s\n' "$build_dir/go-mod" >&2
      cleanup_failed=1
    fi
  fi
  if [[ -n "${build_dir:-}" && "$build_dir" != "${scratch_dir:-}" ]]; then
    if ! rm -rf "$build_dir"; then
      printf 'failed to remove temporary build directory: %s\n' "$build_dir" >&2
      cleanup_failed=1
    fi
  fi
  if [[ -n "${scratch_dir:-}" ]]; then
    if ! rm -rf "$scratch_dir"; then
      printf 'failed to remove temporary scratch directory: %s\n' "$scratch_dir" >&2
      cleanup_failed=1
    fi
  fi
  if [[ "$cleanup_failed" -ne 0 && "$result_code" -eq 0 ]]; then result_code=1; fi
  if ! printf 'exit_code=%s\ncleanup_failed=%s\n' "$result_code" "$cleanup_failed" > "$evidence_dir/result.txt"; then
    printf 'failed to write verification result: %s\n' "$evidence_dir/result.txt" >&2
    if [[ "$result_code" -eq 0 ]]; then result_code=1; fi
  fi
  if [[ "$result_code" -ne 0 ]]; then
    git -C "$root_dir" status --short > "$evidence_dir/failure-git-status.txt" || true
  fi
  exit "$result_code"
}
trap finish EXIT
trap 'printf "verification failed at line %s: %s\n" "$LINENO" "$BASH_COMMAND" >&2' ERR

case "$expected_os/$expected_arch" in
  linux/amd64) runner_os=Linux; runner_arch=X64; machine=x86_64; nix_platform=x86_64-linux ;;
  linux/arm64) runner_os=Linux; runner_arch=ARM64; machine=aarch64; nix_platform=aarch64-linux ;;
  darwin/amd64) runner_os=macOS; runner_arch=X64; machine=x86_64; nix_platform=x86_64-darwin ;;
  darwin/arm64) runner_os=macOS; runner_arch=ARM64; machine=arm64; nix_platform=aarch64-darwin ;;
  *) printf 'unsupported platform: %s/%s\n' "$expected_os" "$expected_arch" >&2; exit 1 ;;
esac

[[ "$candidate_sha" =~ ^[0-9a-f]{40}$ ]] || fail_check "$LINENO"
[[ "$(git -C "$root_dir" rev-parse HEAD)" == "$candidate_sha" ]] || fail_check "$LINENO"
[[ -z "$(git -C "$root_dir" status --porcelain --untracked-files=all)" ]] || fail_check "$LINENO"
[[ "${RUNNER_OS:-}" == "$runner_os" && "${RUNNER_ARCH:-}" == "$runner_arch" ]] || fail_check "$LINENO"
[[ "$(uname -m)" == "$machine" ]] || fail_check "$LINENO"
if [[ "$expected_os" == linux ]]; then
  [[ "$(uname -s)" == Linux ]] || fail_check "$LINENO"
else
  [[ "$(uname -s)" == Darwin ]] || fail_check "$LINENO"
  translated="$(sysctl -n sysctl.proc_translated 2>/dev/null || true)"
  hardware_arm="$(sysctl -n hw.optional.arm64 2>/dev/null || true)"
  [[ -z "$translated" || "$translated" == 0 ]] || fail_check "$LINENO"
  if [[ "$expected_arch" == arm64 ]]; then
    [[ "$hardware_arm" == 1 ]] || fail_check "$LINENO"
  else
    [[ "$hardware_arm" != 1 ]] || fail_check "$LINENO"
  fi
  printf 'translated=%s\nhardware_arm=%s\n' "$translated" "$hardware_arm" >> "$evidence_dir/runner.txt"
  sw_vers >> "$evidence_dir/runner.txt"
fi

scratch_dir="$(mktemp -d "${PIG_PLATFORM_SCRATCH_PARENT:-/tmp}/pig-platform.XXXXXXXX")"
scratch_dir="$(cd "$scratch_dir" && pwd -P)"
printf 'scratch_dir=%s\n' "$scratch_dir" >> "$evidence_dir/runner.txt"
if [[ -n "${PIG_PLATFORM_CACHE_DIR:-}" ]]; then
  build_dir="$(mktemp -d "$PIG_PLATFORM_CACHE_DIR/pig-platform.XXXXXXXX")"
else
  build_dir="$scratch_dir"
fi
build_dir="$(cd "$build_dir" && pwd -P)"
printf 'build_dir=%s\n' "$build_dir" >> "$evidence_dir/runner.txt"
mkdir -p "$scratch_dir/tmp" "$build_dir/go-build" "$build_dir/go-mod" "$build_dir/go-tmp" "$scratch_dir/pig-home/agent"
if [[ "${PIG_PLATFORM_RECORD_CACHE_IDENTITY:-}" == 1 ]]; then
  [[ "$expected_os" == darwin && "$build_dir" == "$scratch_dir" ]] || fail_check "$LINENO"
  platform_id=$(stat -f '%d:%i' "$scratch_dir") || fail_check "$LINENO"
  cache_id=$(stat -f '%d:%i' "$build_dir/go-mod") || fail_check "$LINENO"
  printf '%s\n%s\n%s\n' "$scratch_dir" "$platform_id" "$cache_id" > "$evidence_dir/cache-identity.txt"
fi
export TMPDIR="$scratch_dir/tmp" GOCACHE="$build_dir/go-build" GOMODCACHE="$build_dir/go-mod" GOTMPDIR="$build_dir/go-tmp"
export GOPATH="$build_dir/go" GOTOOLCHAIN=local CGO_ENABLED=1 GOENV=off
export PIG_HOME="$scratch_dir/pig-home" PIG_CODING_AGENT_DIR="$scratch_dir/pig-home/agent"
export PIG_OFFLINE=1 PI_OFFLINE=1 PIG_USE_PI_DIRS=0
unset GOOS GOARCH GOFLAGS
export GOWORK=off

go version | tee "$evidence_dir/go-version.txt"
go env -json GOVERSION GOHOSTOS GOHOSTARCH GOOS GOARCH CGO_ENABLED GOROOT GOWORK > "$evidence_dir/go-env.json"
[[ "$(go env GOVERSION)" == go1.27.4 ]] || fail_check "$LINENO"
[[ "$(go env GOHOSTOS)" == "$expected_os" && "$(go env GOOS)" == "$expected_os" ]] || fail_check "$LINENO"
[[ "$(go env GOHOSTARCH)" == "$expected_arch" && "$(go env GOARCH)" == "$expected_arch" ]] || fail_check "$LINENO"
[[ "$(go env CGO_ENABLED)" == 1 ]] || fail_check "$LINENO"
shasum -a 256 "$(command -v go)" > "$evidence_dir/go-binary.sha256"

pig_module=v0.8.0
release_commit=73585394f40cde45fd40889db265179ac3c2af99
archive="pig-${pig_module#v}-$expected_os-$expected_arch.tar.gz"
printf 'stock-release-archive\n' > "$evidence_dir/evidence-kind.txt"
nix_value() {
  awk -F '"' -v platform="$nix_platform" -v field="$1" '
    $2 == platform && $0 ~ /= *[{]/ { inside = 1; next }
    inside && /^[[:space:]]*};/ { exit }
    inside && $1 ~ ("^[[:space:]]*" field "[[:space:]]*=") { print $2; found++ }
    END { if (found != 1) exit 1 }
  ' "$root_dir/devenv.nix"
}

pinned_archive="$(nix_value archive)"
pinned_root="$(nix_value root)"
pinned_sri="$(nix_value hash)"
[[ "$pinned_archive" == "$archive" && "$pinned_root" == "${archive%.tar.gz}" ]] || fail_check "$LINENO"
release_url="https://github.com/MichaelKinsy/PiG/releases/download/$pig_module"
curl --fail --silent --show-error --location --retry 3 "$release_url/SHA256SUMS" -o "$evidence_dir/SHA256SUMS"
curl --fail --silent --show-error --location --retry 3 "$release_url/$archive" -o "$scratch_dir/$archive"
official_sha="$(awk -v name="$archive" '$2 == name { print tolower($1) }' "$evidence_dir/SHA256SUMS")"
actual_sha="$(shasum -a 256 "$scratch_dir/$archive" | awk '{ print $1 }')"
actual_sri="$(perl -MMIME::Base64 -e 'print "sha256-", encode_base64(pack("H*", $ARGV[0]), "")' "$actual_sha")"
printf 'archive=%s\nofficial_sha256=%s\nactual_sha256=%s\npinned_sri=%s\nactual_sri=%s\n' "$archive" "$official_sha" "$actual_sha" "$pinned_sri" "$actual_sri" | tee "$evidence_dir/archive-checksums.txt"
[[ "$official_sha" =~ ^[0-9a-f]{64}$ && "$actual_sha" == "$official_sha" && "$actual_sri" == "$pinned_sri" ]] || fail_check "$LINENO"

tar -tzf "$scratch_dir/$archive" > "$evidence_dir/archive-contents.txt"
grep -Fx "$pinned_root/pig" "$evidence_dir/archive-contents.txt" >/dev/null
mkdir -p "$scratch_dir/extract" "$scratch_dir/bin"
tar -xzf "$scratch_dir/$archive" -C "$scratch_dir/extract" "$pinned_root/pig"
install -m 755 "$scratch_dir/extract/$pinned_root/pig" "$scratch_dir/bin/pig"
export PATH="$scratch_dir/bin:$PATH"

pig_file="$(file -b "$(command -v pig)")"
case "$expected_os/$expected_arch" in
  linux/amd64) [[ "$pig_file" == *ELF* && "$pig_file" == *x86-64* ]] || fail_check "$LINENO" ;;
  linux/arm64) [[ "$pig_file" == *ELF* && "$pig_file" == *aarch64* ]] || fail_check "$LINENO" ;;
  darwin/amd64) [[ "$pig_file" == *Mach-O* && "$pig_file" == *x86_64* ]] || fail_check "$LINENO" ;;
  darwin/arm64) [[ "$pig_file" == *Mach-O* && "$pig_file" == *arm64* ]] || fail_check "$LINENO" ;;
esac
printf '%s\n' "$pig_file" > "$evidence_dir/pig-binary.txt"
shasum -a 256 "$(command -v pig)" >> "$evidence_dir/pig-binary.txt"
pig version | tee "$evidence_dir/pig-version.txt"
grep -Fxq "pig: ${pig_module#v}" "$evidence_dir/pig-version.txt" || fail_check "$LINENO"
grep -Fxq 'go: go1.27.4' "$evidence_dir/pig-version.txt" || fail_check "$LINENO"
grep -Fxq "platform: $expected_os/$expected_arch" "$evidence_dir/pig-version.txt" || fail_check "$LINENO"
grep -Fxq "build: $release_commit" "$evidence_dir/pig-version.txt" || fail_check "$LINENO"
go version -m "$(command -v pig)" > "$evidence_dir/pig-build-info.txt"

for module in extensions/pig-litter scripts; do
  name="$(basename "$module")"
  go -C "$root_dir/$module" mod download
  for dependency in PiG PiG/extensions/sdk; do
    info="$evidence_dir/$name-$(basename "$dependency")-module.json"
    go -C "$root_dir/$module" list -m -json "github.com/MichaelKinsy/$dependency" > "$info"
    jq --exit-status --arg version "$pig_module" --arg path "github.com/MichaelKinsy/$dependency" '
      .Path == $path and .Version == $version and .Replace == null and .Main != true
    ' "$info" >/dev/null || fail_check "$LINENO"
  done
done

[[ ! -e "$root_dir/pig-source.json" && ! -e "$root_dir/patches/pig-0.7.0-integrated.patch" ]] || fail_check "$LINENO"
[[ ! -e "$root_dir/extensions/go.work" && ! -L "$root_dir/extensions/go.work" ]] || fail_check "$LINENO"
export GOPROXY=off
bash "$root_dir/scripts/check-pig-extension.sh" --registration-only --evidence-dir "$evidence_dir" 2>&1 | tee "$evidence_dir/check-pig-extension.log"

for binary_info in "$evidence_dir/source-runner-info.txt" "$evidence_dir/standalone-build-info.txt" "$evidence_dir/probe-build-info.txt"; do
  expected_cgo=1
  if [[ "$binary_info" == "$evidence_dir/source-runner-info.txt" ]]; then expected_cgo=0; fi
  awk -v sdk="$pig_module" '
    $1 == "dep" && $2 == "github.com/MichaelKinsy/PiG/extensions/sdk" && $3 == sdk { found = 1 }
    END { exit !found }
  ' "$binary_info" || fail_check "$LINENO"
  grep -Fqx "$(printf '\tbuild\tGOOS=%s' "$expected_os")" "$binary_info" || fail_check "$LINENO"
  grep -Fqx "$(printf '\tbuild\tGOARCH=%s' "$expected_arch")" "$binary_info" || fail_check "$LINENO"
  grep -Fqx "$(printf '\tbuild\tCGO_ENABLED=%s' "$expected_cgo")" "$binary_info" || fail_check "$LINENO"
  if grep -Eq '^[[:space:]]*build[[:space:]]+-tags=' "$binary_info"; then fail_check "$LINENO"; fi
done

if [[ $# -gt 0 ]]; then "$@"; fi
[[ "$(git -C "$root_dir" rev-parse HEAD)" == "$candidate_sha" ]] || fail_check "$LINENO"
[[ -z "$(git -C "$root_dir" status --porcelain --untracked-files=all)" ]] || fail_check "$LINENO"
printf 'verified candidate %s on %s/%s\n' "$candidate_sha" "$expected_os" "$expected_arch"
