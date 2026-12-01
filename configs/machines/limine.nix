{
  boot.loader.limine = {
    enable                = true;
    maxGenerations        = 10;

    secureBoot = {
      enable                = true;
      autoGenerateKeys      = true;
      autoEnrollKeys.enable = true;
    };
  };
}
