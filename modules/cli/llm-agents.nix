{ inputs, ... }: {
  flake.modules.nixos.base = { pkgs, ... }: {
    nixpkgs.overlays = [ inputs.llm-agents.overlays.shared-nixpkgs ];

    nix.settings = {
      extra-substituters        = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
    };

    environment.systemPackages = with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
      antigravity-cli
      claude-code
      codex
      herdr-app
      hermes-agent
      omp
      opencode2
    ];
  };
}
