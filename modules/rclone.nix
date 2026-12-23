{ config, pkgs, ... }:

{
  # Keep ~/.config/rclone/rclone.conf unmanaged (contains OAuth tokens)
  home.packages = [ pkgs.rclone ];

  systemd.user.services.rclone-house-construction = {
    Unit = {
      Description = "Two-way sync Google Drive House Construction folder with local";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = ''${pkgs.rclone}/bin/rclone bisync "${config.home.homeDirectory}/Documents/personal/House Construction" gdrive: --drive-root-folder-id=1LKR5_319Wgt7Jm_PP-LZX-VNIbEux_jz --create-empty-src-dirs --resilient --recover --log-level=INFO'';
    };
  };

  systemd.user.timers.rclone-house-construction = {
    Unit = {
      Description = "Hourly sync of Google Drive House Construction folder";
    };
    Timer = {
      OnBootSec = "2min";
      OnUnitActiveSec = "1h";
      Persistent = true;
    };
    Install = {
      WantedBy = [ "timers.target" ];
    };
  };
}
