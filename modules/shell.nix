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
