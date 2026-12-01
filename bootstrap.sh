#!/usr/bin/env bash
# First rebuild on a fresh install, using the extra binary caches from flake.nix.
#
# A fresh system doesn't know about the caches yet (they only take effect after
# the first rebuild), so this reads them from this flake's own config and passes
# them to nixos-rebuild. The caches stay defined in one place: flake.nix.
#
# Usage:   ./bootstrap.sh <host> [switch|boot|test]   (default: switch)
# Dry run: DRY_RUN=1 ./bootstrap.sh <host>             (print, don't rebuild)

set -euo pipefail

flake_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
host="${1:-}"
action="${2:-switch}"

# Flakes aren't enabled on a fresh install either.
export NIX_CONFIG="experimental-features = nix-command flakes"

hosts="$(nix eval --raw "$flake_dir#nixosConfigurations" \
  --apply 'c: builtins.concatStringsSep " " (builtins.attrNames c)')"

if [[ -z "$host" || " $hosts " != *" $host "* ]]; then
  echo "usage: $0 <host> [switch|boot|test]" >&2
  echo "hosts: $hosts" >&2
  exit 1
fi

setting() {
  nix eval --raw "$flake_dir#nixosConfigurations.$host.config.nix.settings.$1" \
    --apply 'builtins.concatStringsSep " "'
}

substituters="$(setting extra-substituters)"
keys="$(setting extra-trusted-public-keys)"

if [[ -z "$substituters" || -z "$keys" ]]; then
  echo "error: no extra-substituters or extra-trusted-public-keys found for $host" >&2
  exit 1
fi

nix_config="experimental-features = nix-command flakes
extra-substituters = $substituters
extra-trusted-public-keys = $keys"

echo "Caches:"
tr ' ' '\n' <<< "$substituters" | sed 's/^/  /'
echo

cmd=(sudo env "NIX_CONFIG=$nix_config" nixos-rebuild "$action" --flake "$flake_dir#$host")

if [[ -n "${DRY_RUN:-}" ]]; then
  printf '%q ' "${cmd[@]}"
  echo
else
  "${cmd[@]}"
fi
