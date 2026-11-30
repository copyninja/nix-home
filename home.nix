{ config, pkgs, lib, ... }:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "vasudev";
  home.homeDirectory = "/home/vasudev";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
    nil
    nixfmt-rfc-style
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    ".doom.d" = {
      source = ./doom.d;
      recursive = true;
    };
  };

  # tmux status-right helpers (need `acpi` on PATH)
  xdg.configFile."tmux/scripts".source = ./tmux/scripts;

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/vasudev/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/.opencode/bin"
  ];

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

  programs.git = {
    enable = true;
    includes = [
      { path = "~/.config/git/local.gitconfig"; }
    ];
    settings = {
      alias = {
        tree = "log --oneline --decorate --graph";
        b = "branch -a";
        mr = "!sh -c 'git fetch $1 merge-requests/$2/head:mr-$1-$2 && git checkout mr-$1-$2' -";
      };
    };
  };

  programs.tmux = {
    enable = true;
    historyLimit = 10000;
    terminal = "screen-256color";
    escapeTime = 10;
    keyMode = "emacs";
    baseIndex = 1;
    focusEvents = true;
    extraConfig = ''
      setw -g xterm-keys on
      set -sg repeat-time 600

      # Key bindings
      bind-key C-b last-window

      # Emacs style copy mode
      bind-key Escape copy-mode
      bind-key C-y paste-buffer
      bind-key C-p saveb /tmp/tmux-buffer \; run-shell "cat /tmp/tmux-buffer | xclip"

      # Reload tmux config
      bind r source-file ~/.config/tmux/tmux.conf \; display "Config reloaded"

      # First pane to index 1
      set -g pane-base-index 1

      setw -g automatic-rename on
      set -g renumber-windows on
      set -g set-titles on

      set -g display-panes-time 800
      set -g display-time 1000
      set -g status-interval 10

      # Clear both screen and history
      bind -n C-l send-keys C-l \; run 'sleep 0.1' \; clear-history

      # Toggle synchronize panes
      bind a set-window-option synchronize-panes

      # Activity
      set -g monitor-activity on
      set -g visual-activity on
      set -g visual-bell on

      # Split windows with | and -
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      unbind '"'

      # Status line lengths & colors
      set -g status-left-length 30
      set -g status-right-length 150
      set -g pane-active-border-style fg=colour1
      set -g status-bg colour0

      set -g status-left '#[bg=colour7]#[fg=colour0]#{?client_prefix,#[bg=colour2],} #H #[bg=colour0]#[fg=colour7]#{?client_prefix,#[fg=colour2],}#{?window_zoomed_flag, 🔍 ,}#[fg=colour1]  '
      set -g status-right '#[fg=colour7]#[bg=colour7] #[fg=colour2]#(~/.config/tmux/scripts/uptime.sh) #[fg=colour1]#[fg=colour3]#[bg=colour3]#[fg=colour0]  #(~/.config/tmux/scripts/battery.sh) #[bg=colour3]#[fg=colour1]#[bg=colour1]#[fg=colour0] %b %d %H:%M '

      set -g window-status-current-format "#[fg=colour0]#[bg=colour4]#[fg=colour7]#[bg=colour4]#I* #[fg=colour7] #W #[fg=colour4]#[bg=colour0]"
      set -g window-status-format "#[fg=colour244]#[bg=colour0]#I#[fg=colour240]: #W"

      # Window navigation
      bind-key -n C-right next
      bind-key -n C-left prev
      bind -n S-Left previous-window
      bind -n S-Right next-window
    '';
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # kaageModule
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
