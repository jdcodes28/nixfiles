# Shared helpers for bootstrap.sh and install.sh.
# Reads flake hosts and extra binary caches directly from flake.nix configs
# so caches stay defined in one place.

# Flakes aren't enabled by default on a fresh NixOS install or minimal ISO.
export NIX_CONFIG="experimental-features = nix-command flakes"

list_hosts() {
  local flake_dir="$1"
  nix eval --raw "$flake_dir#nixosConfigurations" \
    --apply 'c: builtins.concatStringsSep " " (builtins.attrNames c)'
}

validate_host() {
  local flake_dir="$1"
  local host="$2"
  local usage="$3"
  local hosts

  hosts="$(list_hosts "$flake_dir")"

  if [[ -z "$host" || " $hosts " != *" $host "* ]]; then
    echo "usage: $usage" >&2
    echo "hosts: $hosts" >&2
    return 1
  fi
}

flake_nix_setting() {
  local flake_dir="$1"
  local host="$2"
  local key="$3"

  nix eval --raw "$flake_dir#nixosConfigurations.$host.config.nix.settings.$key" \
    --apply 'builtins.concatStringsSep " "'
}

# Populates NIX_CACHE_CONFIG (suitable for `env NIX_CONFIG=...`) and prints the
# caches that will be used.
get_caches() {
  local flake_dir="$1"
  local host="$2"
  local substituters keys

  substituters="$(flake_nix_setting "$flake_dir" "$host" extra-substituters)"
  keys="$(flake_nix_setting "$flake_dir" "$host" extra-trusted-public-keys)"

  if [[ -z "$substituters" || -z "$keys" ]]; then
    echo "error: no extra-substituters or extra-trusted-public-keys found for $host" >&2
    return 1
  fi

  NIX_CACHE_CONFIG="experimental-features = nix-command flakes
extra-substituters = $substituters
extra-trusted-public-keys = $keys"

  echo "Caches:"
  tr ' ' '\n' <<< "$substituters" | sed 's/^/  /'
  echo
}

# Run a command with sudo and the flake's extra binary caches in NIX_CONFIG.
# Respects DRY_RUN=1.
run_with_caches() {
  local cmd=(sudo env "NIX_CONFIG=$NIX_CACHE_CONFIG" "$@")

  if [[ -n "${DRY_RUN:-}" ]]; then
    printf '%q ' "${cmd[@]}"
    echo
  else
    "${cmd[@]}"
  fi
}
