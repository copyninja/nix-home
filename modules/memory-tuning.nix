{ pkgs, ... }:

{
  # Expose RAM-aware memory tuning helper on PATH (~/.local/bin/tune-memory).
  # Root-level /etc/sysctl.d and /etc/tmpfiles.d files are installed explicitly
  # via `sudo tune-memory install` so `home-manager switch` stays unprivileged.
  home.file.".local/bin/tune-memory" = {
    source = ../files/memory-tuning/tune-memory.sh;
    executable = true;
  };
}
