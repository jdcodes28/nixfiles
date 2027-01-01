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
# shellcheck source=lib/nix-caches.sh
source "$flake_dir/lib/nix-caches.sh"

host="${1:-}"
action="${2:-switch}"

validate_host "$flake_dir" "$host" "$0 <host> [switch|boot|test]"
get_caches "$flake_dir" "$host"

run_with_caches nixos-rebuild "$action" --flake "$flake_dir#$host"
