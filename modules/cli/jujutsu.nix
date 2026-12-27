{
  flake.modules.homeManager.base = {
    programs.jujutsu = {
      enable = true;

      settings = {
        revsets.git-sign-on-push = "~signed() & mine()";

        signing = {
          backend = "ssh";
          behavior = "drop";
        };

        ui.show-cryptographic-signatures = true;

        "--scope" = [];
      };
    };
  };
}
