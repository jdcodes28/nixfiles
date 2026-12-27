{
  flake.modules.homeManager.desktop = {
    programs.kitty = {
      enable = true;

      font = {
        name = "MonoLisa Variable";
        size = 12;
      };

      keybindings = {
        "kitty_mod+t" = "new_tab_with_cwd";
        "kitty_mod+w" = "close_window_with_confirmation";
      };

      settings = {
        confirm_os_window_close = 1;
        enable_audio_bell = true;
        tab_bar_edge = "top";
        tab_bar_style = "powerline";
      };
    };
  };
}
