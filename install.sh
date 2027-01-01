#!/usr/bin/env bash
# Fresh NixOS install from the minimal installer ISO using disko + nixos-install,
# with the extra binary caches from flake.nix.
#
# Usage:    ./install.sh <host>
# Dry run:  DRY_RUN=1 ./install.sh <host>     (print commands without wiping/installing)
# Retry:    SKIP_DISKO=1 ./install.sh <host>  (skip disko if /mnt is already mounted)

set -euo pipefail

flake_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/nix-caches.sh
source "$flake_dir/lib/nix-caches.sh"

host="${1:-}"

validate_host "$flake_dir" "$host" "$0 <host>"

# Pre-flight checks BEFORE disko touches any disk.
device="$(nix eval --raw "$flake_dir#nixosConfigurations.$host.config.host.disk.device" 2>/dev/null || true)"
if [[ -z "$device" || "$device" == *REPLACE_WITH* ]]; then
  echo "error: host.disk.device is not set for '$host' (got: '${device:-null}')" >&2
  echo "hint:  run 'ls -l /dev/disk/by-id/' and set host.disk.device in modules/hosts/$host/default.nix" >&2
  exit 1
fi

user="$(nix eval --raw "$flake_dir#nixosConfigurations.$host.config.home-manager.users" \
  --apply 'u: builtins.head (builtins.attrNames u)')"

get_caches "$flake_dir" "$host"

echo "Host:   $host"
echo "User:   $user"
echo "Device: $device"
echo

if [[ -z "${DRY_RUN:-}" && -z "${SKIP_DISKO:-}" ]]; then
  if [[ ! -b "$device" ]]; then
    echo "error: target device '$device' does not exist or is not a block device" >&2
    echo "hint:  check 'ls -l /dev/disk/by-id/'" >&2
    exit 1
  fi

  echo "Target disk details:"
  lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,MOUNTPOINT "$device"
  echo

  read -r -p "Type 'yes' to WIPE $device and install $host: " confirm
  if [[ "$confirm" != "yes" ]]; then
    echo "Aborted."
    exit 1
  fi
  echo
fi

if [[ -z "${SKIP_DISKO:-}" ]]; then
  if [[ -n "${DRY_RUN:-}" ]]; then
    run_with_caches nix build --no-link --print-out-paths \
      "$flake_dir#nixosConfigurations.$host.config.system.build.diskoScript"
    echo "sudo <diskoScript>"
  else
    disko_script="$(sudo env "NIX_CONFIG=$NIX_CACHE_CONFIG" \
      nix build --no-link --print-out-paths \
      "$flake_dir#nixosConfigurations.$host.config.system.build.diskoScript")"
    sudo "$disko_script"
  fi
fi

run_with_caches nixos-install --root /mnt --no-root-passwd --flake "$flake_dir#$host"

if [[ -n "${DRY_RUN:-}" ]]; then
  echo "sudo nixos-enter --root /mnt -c 'passwd $user'"
else
  echo
  echo "Set login password for '$user':"
  sudo nixos-enter --root /mnt -c "passwd $user"
  echo
  echo "Install complete. You can now reboot."
fi
