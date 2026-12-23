{ ... }:

{
  # tmux status-right helpers (need `acpi` on PATH)
  xdg.configFile."tmux/scripts".source = ../files/tmux/scripts;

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
}
