{ pkgs, ... }:

{
  imports = [
    ./modules/shell.nix
    ./modules/git.nix
    ./modules/tmux.nix
    ./modules/emacs.nix
    ./modules/kaage.nix
    ./modules/debian.nix
    ./modules/gpg.nix
    ./modules/rclone.nix
    ./modules/memory-tuning.nix
  ];

  home.username = "vasudev";
  home.homeDirectory = "/home/vasudev";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    nil
    nixfmt-rfc-style
  ];

  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/.opencode/bin"
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Add e.g. "trixie" here and run `home-manager switch` to create its tarball
  debian.sbuildDistributions = [ "unstable" ];
}
