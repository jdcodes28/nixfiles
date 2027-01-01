{
  description = "muh NixOS config flake (dendritic)";

  inputs = {
    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    fontlab = {
      url   = "github:vladgabrielboca/fontlab";
      flake = false;
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    win2xcur = {
      url = "github:jdcodes28/win2xcur";
      flake = false;
    };

    fast-nix-gc.url        = "github:Mic92/fast-nix-gc";
    helium.url             = "github:greyxp1/helium-flake";
    helix.url              = "github:helix-editor/helix";
    import-tree.url        = "github:vic/import-tree";
    llm-agents.url         = "github:numtide/llm-agents.nix";
    luciole.url            = "github:noctalia-dev/luciole/cachix";
    nixpkgs.url            = "github:NixOS/nixpkgs/nixos-unstable";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    noctalia.url           = "github:noctalia-dev/noctalia/cachix";
    umbriel.url            = "github:noctalia-dev/umbriel/cachix";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
