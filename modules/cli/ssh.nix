{
  flake.modules.nixos.desktop.environment.sessionVariables.SSH_AUTH_SOCK =
    "$HOME/.bitwarden-ssh-agent.sock";

  flake.modules.homeManager.base.programs.ssh = {
    enable = true;
    extraConfig = ''
      Host *
        IdentityAgent ~/.bitwarden-ssh-agent.sock

      Host github_personal
        HostName github.com
        User git
        IdentityFile ~/.ssh/github_personal.pub
        IdentitiesOnly yes

      Host codeberg_personal
        HostName codeberg.org
        User git
        IdentityFile ~/.ssh/codeberg_personal.pub
    '';
  };
}
