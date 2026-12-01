{ inputs, pkgs, ... }: {
  home.packages = with pkgs; [
    bat
    btop
    delta
    eza
    fastfetch
    fzf
    jd-diff-patch
    jq
    ripgrep
    traceroute
    tree
    unrar
    zoxide
  ];

  programs = {
    atuin.enable = true;

    carapace = {
      enable = true;
      enableNushellIntegration = true;
    };

    zellij = {
      enable = true;
      settings.theme = "noctalia";
    };
  };

  imports = [
    ./git.nix
    ./jujutsu.nix
    ./kitty.nix
    ./nushell.nix
    ./ssh.nix
    ./starship.nix
    ./yazi.nix
  ];
}
