{ config, pkgs, lib, inputs, ... }: {

  programs.zsh = {
    enable = true;
    defaultKeymap = "emacs";
    shellAliases = {
      lzg = "lazygit";
      lzd = "lazydocker";
      vi = "nvim";
      yy = "yazi";
      pf = "fzf --preview 'bat --color=always --style=numbers,changes {1}'";
    };

    autosuggestion.enable = true;
    prezto.enable = true;
    enableCompletion = true;

    initExtraFirst = ''
      source $HOME/.nix-profile/etc/profile.d/nix.sh
      export VISUAL=$EDITOR

      bindkey '^H' backward-kill-word
      unsetopt alwaystoend


      #THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
      export SDKMAN_DIR="$HOME/.sdkman"
      [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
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
      nodejs.disabled = true;

      php.disabled = true;
      rust.disabled = true;
      golang.disabled = true;
      bun.disabled = true;
      java.disabled = true;
      docker_context.disabled = true;
      container.disabled = true;

      character = {
        success_symbol = "~>";
        error_symbol = "~>(red)";
      };
    };

  };

  # programs.direnv = {
  #   enable = true;
  #   enableFishIntegration = true;
  #   enableBashIntegration = true;
  #   enableNushellIntegration = true;
  #   enableZshIntegration = true;
  #   nix-direnv.enable = true;
  # };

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
    settings = {
      log = { enabled = false; };
      manager = {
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
    prefix = "C-w";
    disableConfirmationPrompt = true;
    terminal = "xterm-256color";
    escapeTime = 0;
    mouse = true;
    extraConfig = ''
      set-option -g status-position top
      set -ga terminal-overrides ',*:Ss=\E[%p1%d q:Se=\E[2 q'
      setw -g mode-keys vi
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

  programs.eza = {
    enable = true;
    enableNushellIntegration = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };
}
