{
  flake.modules.homeManager.base = { pkgs, ... }: {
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
      atuin.enable    = true;
      carapace.enable = true;
      zellij.enable   = true;
    };
  };
}
