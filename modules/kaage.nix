{ config, lib, ... }:

{
  kaageModule = {
    enable = true;
    autoStart = true;
    port = 9091;
    allowedUser = "kamathvasudev@gmail.com";
  };

  systemd.user.services.kaaged.Service.Environment = lib.mkAfter [
    "PATH=${config.home.homeDirectory}/.nix-profile/bin:${config.home.homeDirectory}/.local/bin:/usr/local/bin:/usr/bin:/bin"
    "fish_features=no-query-term"
  ];
}
