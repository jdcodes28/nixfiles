{ ... }: {
  programs.umbriel.settings.output = {
    HDMI-A-1 = {
      mode = "2560x1440@144";
      scale = 1.0;
      transform = "normal";
      position = [ 0 0 ];
    };

    DP-2 = {
      focus_at_startup = true;
      hdr = "auto";
      mode = "3840x2160@160";
      scale = 1.0;
      transform = "normal";
      position = [ 2560 0 ];
    };

    DP-1 = {
      mode = "2560x1440@240";
      scale = 1.0;
      transform = "normal";
      position = [ 6400 0 ];
    };
  };
}

