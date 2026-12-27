{ inputs, ... }: {
  flake.modules.nixos.desktop.xdg.portal.config = {
    umbriel."org.freedesktop.impl.portal.FileChooser" = "luciole";
  };

  flake.modules.homeManager.desktop = {
    imports = [ inputs.luciole.homeModules.default ];

    programs.luciole = {
      enable = true;

      settings.browser = {
        always_show_status_bar     = true;
        background_opacity         = 0.9;
        chooser_show_hidden        = true;
        chooser_show_preview       = true;
        date_format                = "relative";
        directories_first          = true;
        expandable_folders         = true;
        group_by                   = "type";
        hidden_last                = false;
        show_hidden                = true;
        single_click_location_edit = true;
        sort_by                    = "name";
        sort_descending            = false;
      };
    };
  };
}
