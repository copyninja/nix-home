{ ... }:

{
  programs.nushell = {
    enable = true;
    loadSessionVariables = true;
    settings = {
      show_banner = false;
    };
    extraConfig = ''
      use std/util "path add"
      path add "/nix/var/nix/profiles/default/bin"
      path add $"($env.HOME)/.nix-profile/bin"

      $env.GPG_TTY = (try { ^tty | str trim } catch { "" })
      $env.SSH_AUTH_SOCK = (try { ^gpgconf --list-dirs agent-ssh-socket | str trim } catch { "" })
      try { ^gpg-connect-agent updatestartuptty /bye | ignore }
    '';
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      fish_add_path -p "$HOME/.nix-profile/bin"
      fish_add_path -p "$HOME/.local/bin"
      if test -e /usr/share/autojump/autojump.fish
          source /usr/share/autojump/autojump.fish
      end

      set -gx GPG_TTY (tty)
      set -gx SSH_AUTH_SOCK (gpgconf --list-dirs agent-ssh-socket)
      gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1
    '';
  };

  programs.starship = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.carapace = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableNushellIntegration = true;
  };
}
