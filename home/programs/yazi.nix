{ pkgs, ... }:
{
  programs.yazi = {
    enable = true;

    theme = {
      flavor = {
        dark  = "noctalia";
        light = "noctalia";
      };
    };
  };
}

