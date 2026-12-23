{ config, lib, pkgs, ... }:

let
  cfg = config.debian;
  distList = lib.concatStringsSep " " cfg.sbuildDistributions;

  sbuildRefreshScript = pkgs.writeShellScript "sbuild-refresh-tarball" ''
    set -euo pipefail
    CACHE_DIR="${config.home.homeDirectory}/.cache/sbuild"
    MISSING_ONLY="''${1:-}"

    mkdir -p "$CACHE_DIR"

    for dist in ${distList}; do
      TARBALL="$CACHE_DIR/''${dist}-amd64.tar.zst"
      TMP_TARBALL="$CACHE_DIR/''${dist}-amd64.new.tar.zst"

      if [ "$MISSING_ONLY" = "--missing-only" ] && [ -e "$TARBALL" ]; then
        continue
      fi

      rm -f "$TMP_TARBALL"
      /usr/bin/mmdebstrap --include=ca-certificates --skip=output/dev --variant=buildd "$dist" "$TMP_TARBALL" https://deb.debian.org/debian
      mv -f "$TMP_TARBALL" "$TARBALL"
    done
  '';
in
{
  options.debian.sbuildDistributions = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ "unstable" ];
    description = "Debian distributions for which sbuild unshare tarballs are maintained.";
  };

  config = {
    home.file.".dput.cf".source = ../files/dput.cf;
    xdg.configFile."sbuild/config.pl".source = ../files/sbuild/config.pl;

    systemd.user.services.sbuild-refresh-tarball = {
      Unit = {
        Description = "Refresh sbuild unshare tarballs";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${sbuildRefreshScript}";
      };
    };

    systemd.user.services.sbuild-ensure-tarballs = {
      Unit = {
        Description = "Create missing sbuild unshare tarballs";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${sbuildRefreshScript} --missing-only";
      };
    };

    systemd.user.timers.sbuild-refresh-tarball = {
      Unit = {
        Description = "Weekly refresh of sbuild unshare tarballs";
      };
      Timer = {
        OnCalendar = "weekly";
        Persistent = true;
        RandomizedDelaySec = "1h";
      };
      Install = {
        WantedBy = [ "timers.target" ];
      };
    };

    home.activation.sbuildEnsureTarballs = lib.hm.dag.entryAfter [ "reloadSystemd" ] ''
      for dist in ${distList}; do
        if [ ! -e "${config.home.homeDirectory}/.cache/sbuild/''${dist}-amd64.tar.zst" ]; then
          if command -v systemctl >/dev/null 2>&1; then
            $DRY_RUN_CMD systemctl --user start --no-block sbuild-ensure-tarballs.service || true
          fi
          break
        fi
      done
    '';
  };
}
