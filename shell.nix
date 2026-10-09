{ config, pkgs, lib, inputs, ... }: {

  programs.zsh = {
    dotDir = "${config.xdg.configHome}/zsh";
    enable = true;
    defaultKeymap = "emacs";
    shellAliases = {
      lzg = "lazygit";
      lzd = "lazydocker";
      vi = "nvim";
      yy = "yazi";
      pf = "fzf --preview 'bat --color=always --style=numbers,changes {1}'";
      code = "codium";
      reboot2win =
        "sudo grub2-reboot 'Windows Boot Manager (on /dev/nvme1n1p1)' && sudo reboot";
      docker = "podman";
    };

    autosuggestion.enable = true;
    prezto.enable = true;
    enableCompletion = true;

    initContent = lib.mkOrder 1500 ''
      source $HOME/.nix-profile/etc/profile.d/nix.sh
      export VISUAL=$EDITOR

      bindkey '^H' backward-kill-word
      unsetopt alwaystoend
    '';
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      lzg = "lazygit";
      lzd = "lazydocker";
      fzf = "sk";
      vi = "nvim";
      yy = "yazi";
      pf = "fzf --preview 'bat --color=always --style=numbers,changes {1}'";
      ll = "ls -las type";
      code = "codium";
      reboot2win =
        "sudo grub2-reboot 'Windows Boot Manager (on /dev/nvme1n1p1)' && sudo reboot";
      docker = "podman";
    };

    bashrcExtra = ''
      source $HOME/.nix-profile/etc/profile.d/nix.sh
    '';
  };

  programs.nushell = {
    enable = true;
    shellAliases = {
      cat = "bat --paging=never";
      lzg = "lazygit";
      lzd = "lazydocker";
      fzf = "sk";
      vi = "nvim";
      yy = "yazi";
      code = "codium";
      docker = "podman";
    };

    configFile.text = ''
        $env.config = {
          show_banner: false
        }
        
       let $config = {
        filesize_metric: false
        table_mode: rounded
        use_ls_colors: true
      }
    '';
  };

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
  };

  programs.broot = {
    enable = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
    settings = {
      verbs = [
        {
          # invocation = "edit";
          # key = "F2";
          # shortcut = "e";
          # execution = "${pkgs.helix}/bin/hx {file}";
        }
      ];
    };
  };

  programs.carapace = {
    enable = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    enableBashIntegration = false;
    enableNushellIntegration = true;
    enableZshIntegration = true;
    settings = {
      add_newline = false;
      scan_timeout = 10;
      directory.style = "white";
      character = {
        success_symbol = "~>";
        error_symbol = "~>(red)";
      };
    };

  };

  programs.direnv = {
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    enable = true;
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    enableNushellIntegration = true;
    enableBashIntegration = false;
    enableZshIntegration = true;
    flags = [ "--disable-up-arrow" ];
    settings = {
      dialect = "us";
      ignored_commands = [ "cd" "ls" "vi" ];
      search_mode = "skim";
      show_preview = true;
      style = "compact";
    };
  };
  programs.fzf = {
    enable = true;
    tmux.enableShellIntegration = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    changeDirWidgetOptions = [ "--preview 'tree -C {} | head -200'" ];
    defaultCommand = "fd --type f --strip-cwd-prefix";
    defaultOptions = [
      "--bind 'shift-up:preview-page-up,shift-down:preview-page-down'"
      "--bind 'ctrl-e:become($EDITOR {1})'"
      "--bind 'alt-up:preview-up,alt-down:preview-down'"
      "--preview-window 'right:65%'"
      "--delimiter ':'"
    ];
  };
  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
    plugins.piper = pkgs.yaziPlugins.piper;
    settings = {
      log = { enabled = false; };
      # yazi's default "edit" opener uses $EDITOR (nvim); use helix
      opener.edit = [{
        run = ''hx "$@"'';
        block = true;
        for = "unix";
      }];
      opener.bulk-rename = [{
        run = ''hx "$@"'';
        block = true;
      }];
      # markdown preview through glow (piper replaces the old glow.yazi)
      plugin.prepend_previewers = [{
        name = "*.md";
        run = ''piper -- CLICOLOR_FORCE=1 glow -w=$w "$1"'';
      }];
      mgr = {
        ratio = [ 2 2 6 ];
        show_hidden = false;
        sort_by = "mtime";
        sort_dir_first = true;
        sort_reverse = true;
      };
    };
  };

  programs.tmux = {
    enable = true;
    clock24 = true;
    baseIndex = 1;
    prefix = "C-b";
    disableConfirmationPrompt = true;
    terminal = "xterm-256color";
    escapeTime = 0;
    mouse = true;
    extraConfig = ''
      set-option -g status-position top
      set -ga terminal-overrides ',*:Ss=\E[%p1%d q:Se=\E[2 q'
      setw -g mode-keys vi

      # Alt layer: move between panes (hjkl + arrows), jump to windows 1-9
      bind -n M-h select-pane -L
      bind -n M-j select-pane -D
      bind -n M-k select-pane -U
      bind -n M-l select-pane -R
      bind -n M-Left select-pane -L
      bind -n M-Down select-pane -D
      bind -n M-Up select-pane -U
      bind -n M-Right select-pane -R
      bind -n M-S-Left resize-pane -L 5
      bind -n M-S-Down resize-pane -D 3
      bind -n M-S-Up resize-pane -U 3
      bind -n M-S-Right resize-pane -R 5
      ${lib.concatMapStrings (i: ''
        bind -n M-${toString i} select-window -t ${toString i}
      '') (lib.range 1 9)}
      # New windows/splits open in the current directory
      bind c new-window -c "#{pane_current_path}"
      bind n new-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind '"' split-window -v -c "#{pane_current_path}"
      # Splits like nvim/helix (Ctrl+w v/s), plus | and - aliases
      bind v split-window -h -c "#{pane_current_path}"
      bind s split-window -v -c "#{pane_current_path}"
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"

      # Copy mode like nvim: v/V/C-v select, y copies to the system clipboard
      set -s copy-command '${pkgs.wl-clipboard}/bin/wl-copy'
      bind Escape copy-mode
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi V send -X select-line
      bind -T copy-mode-vi C-v send -X rectangle-toggle
      bind -T copy-mode-vi y send -X copy-pipe-and-cancel
      bind -T copy-mode-vi Escape send -X cancel
      # Mouse drag copies but keeps the selection visible
      bind -T copy-mode-vi MouseDragEnd1Pane send -X copy-pipe-no-clear
    '';
    plugins = with pkgs; [
      {
        plugin = inputs.minimal-tmux.packages.${pkgs.system}.default;
        extraConfig = ''
          set -g @minimal-tmux-bg "#da9969"
          set -g @minimal-tmux-use-arrow true
          set -g @minimal-tmux-right-arrow "|"
          set -g @minimal-tmux-left-arrow "|"
          set -g @minimal-tmux-justify "left"
        '';
      }
      tmuxPlugins.cpu
      # {
      #   plugin = tmuxPlugins.rose-pine;
      #   extraConfig = ''
      #     set -g @rose_pine_variant 'main'
      #     set -g @rose_pine_disable_active_window_menu 'on'
      #   '';
      # }
      {
        plugin = tmuxPlugins.mode-indicator;
        extraConfig = ''
          set -g status-right '%Y-%m-%d %H:%M #{tmux_mode_indicator}'
        '';
      }
    ];
  };

  ########################################

  programs.zellij = {
    enable = false;
    enableZshIntegration = true;
  };

  programs.alacritty = {
    enable = true;
    # package = (config.lib.nixGL.wrap pkgs.alacritty);
    package = null;
    settings = {
      colors = {
        primary.background = "#ebebeb";
        normal.blue = "#1d7d67";
      };
      keyboard.bindings = [
        {
          key = "Backspace";
          mods = "Control";
          chars = "\\b";
        }
        {
          key = "N";
          mods = "Control|Shift";
          action = "CreateNewWindow";
        }
        {
          key = "F11";
          action = "ToggleFullscreen";
        }
        # Shift+Enter = newline in Claude Code (what /terminal-setup would add)
        {
          key = "Return";
          mods = "Shift";
          chars = "\\u001b\\r";
        }
      ];

      terminal.shell = {
        program = "/usr/bin/bash";
        args = [ "-l" ];
      };
      window = {
        decorations = "Full";
        padding = {
          x = 5;
          y = 2;
        };
        dynamic_padding = true;
      };
      font = {
        size = 12;
        normal = {
          family = "Iosevka Nerd Font Mono";
          style = "Regular";
        };
        bold = {
          family = "Iosevka Nerd Font Mono";
          style = "Bold";
        };
        italic = {
          family = "Iosevka Nerd Font Mono";
          style = "Italic";
        };
      };
      cursor.style = {
        shape = "Beam";
        blinking = "On";
      };
      general = {
        import = [
          #"${pkgs.alacritty-theme}/gruvbox_material_hard_dark.toml"
          "${pkgs.alacritty-theme}/share/alacritty-theme/github_light_colorblind.toml"
        ];
      };
    };
  };
  programs.eza = {
    enable = true;
    enableNushellIntegration = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };
}
