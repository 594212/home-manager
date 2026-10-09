{ nixgl, config, pkgs, lib, ... }:

{
  home.username = "sul";
  home.homeDirectory = "/home/sul";
  home.stateVersion = "24.11"; # Please read the comment before changing.

  fonts.fontconfig.enable = true;

  # nixGL.packages = nixgl.packages;
  # nixGL.defaultWrapper = "mesa";
  # nixGL.offloadWrapper = "nvidiaPrime";

  home.packages = with pkgs; [
    # wl-copy in its own session: apps (e.g. claude) spawn it in their process
    # group, so Ctrl+Z would stop it too and every paste would hang forever.
    (writeShellScriptBin "wl-copy" ''
      exec ${util-linux}/bin/setsid ${wl-clipboard}/bin/wl-copy "$@"
    '')

    uv
    elan

    vim
    micro
    btop

    elvish

    #c lang
    ninja
    # xmake
    # cmake
    pkg-config
    gf

    # gnumake
    # clang
    # llvm
    # lld

    #zig
    zig
    zls

    go
    tinygo
    php
    # ruby_3_4
    # python39
    nodejs_22
    typescript
    deno

    dart-sass
    bun
    closurecompiler

    #rust
    # cargo
    # rustc
    # openssl
    # openssl.dev
    # perl
    # emscripten

    #utils
    xh
    jq
    fd
    xsel
    tldr
    ripgrep
    skim
    bat
    glow
    plantuml-c4
    # ventoy
    # mangohud //fps checker
    # imagemagick
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.droid-sans-mono
    nerd-fonts.hack
    nerd-fonts.iosevka

    #lsp
    vscode-langservers-extracted
    nodePackages.typescript-language-server
    lua-language-server
    taplo
    nil
    #fmt
    nixfmt-classic
    gopls
    golines
    gofumpt

    #docs
    # asciidoctor-with-extensions

    #browsers
    # firefox
    w3m
    urlencode

    mermaid-cli
  ];

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "sul";
        email = "su1im69n@gmail.com";
      };
      init.defaultBranch = "main";
      core.editor = "hx";
      diff.tool = "nvimdiff";
    };
  };

  home.file = { };
  home.sessionPath = [
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
    "$HOME/.local/bin"
    "$HOME/.cache/.bun/bin"
    "$HOME/opt/flutter/bin"
    "$HOME/c3"
    "$HOME/android/sdk/platform-tools"
    "$HOME/android/sdk/cmdline-tools/latest/bin"
    "$HOME/android/sdk/emulator"
    "$HOME/.local/texlive/current/bin/x86_64-linux"
    # CUDA from NVIDIA's dnf repo; the alternatives symlink picks the version
    "/usr/local/cuda/bin"
  ];
  home.file = {
    ".config/elvish" = {
      source = ./elvish;
      recursive = true;
    };
  };
  home.sessionVariables = {
    PKG_CONFIG_PATH =
      "${pkgs.openssl.dev}/lib/pkgconfig:/usr/lib/pkgconfig:/usr/lib64/pkgconfig:/usr/share/pkgconfig:/usr/local/lib/pkgconfig";
    DOCKER_HOST = "unix:///run/user/1000/podman/podman.sock";
    OPENSSL_DEV = "openssl.dev";
    # less (git, glow, man): wheel/touchpad scrolling needs --mouse, esp. under tmux
    LESS = "-FRX --mouse --wheel-lines=3";
    SUDO_EDITOR = "${pkgs.helix}/bin/hx";
    # Flutter/Android: SDK and JDK come from Android Studio (/opt/android-studio)
    ANDROID_HOME = "$HOME/android/sdk";
    ANDROID_SDK_ROOT = "$HOME/android/sdk";
  };

  programs.home-manager.enable = true;
  xdg.enable = true;
  xdg.mime.enable = true;
  targets.genericLinux.enable = true;

  # The critical missing piece for me
  xdg.systemDirs.data =
    [ "${config.home.homeDirectory}/.nix-profile/share/applications" ];

  programs.helix = {
    enable = true;
    settings = {
      editor = {
        line-number = "relative";
        auto-completion = false;
        cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };
      };
      theme = "cyan_light_alacritty";
      keys.normal = { "C-n" = [ "search_selection" "extend_search_next" ]; };
      keys.insert = {
        # Alacritty sends Shift+Enter as ESC CR (for Claude Code), which helix reads as Alt+Enter
        "A-ret" = "insert_newline";
        # Word motions; helix has none in insert mode by default
        "C-left" = "move_prev_word_start";
        "C-right" = [ "move_next_word_end" "move_char_right" ];
        "A-b" = "move_prev_word_start";
        "A-f" = [ "move_next_word_end" "move_char_right" ];
      };
    };
    # cyan_light with its background matched to alacritty's primary.background
    themes.cyan_light_alacritty = {
      inherits = "cyan_light";
      palette = {
        shade00 = "#ebebeb";
        background = "#ebebeb";
      };
    };
    languages = {
      # Through lspmux, so rust-analyzer outlives helix (see services below)
      language-server.rust-analyzer = with pkgs; {
        command = "${lspmux}/bin/lspmux";
        args =
          [ "client" "--server-path" "${rust-analyzer}/bin/rust-analyzer" ];
      };
      language = [
        {
          auto-format = true;
          formatter = { command = "nixfmt"; };
          name = "nix";
        }
        {
          name = "c";
          auto-format = false;
          language-servers = [ ];
        }
      ];
    };
  };

  # glow: when piped (glow f.md | less) it sees no TTY and drops all color,
  # so let it run the pager itself (less -r) instead; `glow -t` is the TUI
  xdg.configFile."glow/glow.yml".text = ''
    style: "${config.xdg.configHome}/glow/light.json"
    pager: true
    mouse: true
    width: 100
  '';
  # glamour's stock light style (glow/light.json, glamour v0.8.0) with plain
  # text for chroma error/punctuation/operator: untagged code blocks with
  # box-drawing trees otherwise get red-on-pink branches
  xdg.configFile."glow/light.json".text = builtins.toJSON
    (lib.recursiveUpdate (lib.importJSON ./glow/light.json) {
      code_block.chroma = let plain = { color = "#2A2A2A"; };
      in {
        error = plain;
        punctuation = plain;
        operator = plain;
      };
    });

  # lspmux keeps language servers alive (default 5 min) after the last helix closes
  xdg.configFile."lspmux/config.toml".text = ''
    pass_environment = ["PATH", "HOME", "RUSTUP_HOME", "CARGO_HOME"]
  '';
  systemd.user.services.lspmux = {
    Unit.Description = "lspmux language server multiplexer";
    Service.ExecStart = "${pkgs.lspmux}/bin/lspmux server";
    Service.Restart = "on-failure";
    Install.WantedBy = [ "default.target" ];
  };

  programs.lazygit = {
    enable = true;
    settings.promptToReturnFromSubprocess = false;
    settings.customCommands = [
      {
        key = "E";
        context = "global";
        prompts = [{
          type = "input";
          title = "Commit Message:";
          initialValue = "";
        }];
        command =
          ''git commit --allow-empty -m "{{index .PromptResponses 0}}"'';
        loadingText = "Initializing commit...";
      }
      {
        key = "<c-e>";
        context = "global";
        command = "git commit --allow-empty";
        output = "terminal";
      }
    ];
  };

  programs.lazydocker = {
    enable = true;
    settings = {
      gui.returnImmediately = true;
      gui.theme = {
        # activeBorderColor = [ "red" "bold" ];
        # inactiveBorderColor = [ "blue" ];
      };
      commandTemplates.dockerCompose = "podman-compose";
      customCommands = {
        containers = [
          {
            name = "bash";
            attach = true;
            command = "podman exec -it {{ .Container.ID }} bash";
            serviceNames = [ ];
          }
          {
            name = "postgres";
            attach = true;
            command = "podman exec -it {{ .Container.ID }} psql";
            serviceNames = [ ];
          }
        ];
      };
    };

  };

  # No favorites pinned: the dash holds only running apps. Super+1-9 comes from
  # the Dash to Dock extension (installed outside Nix), which numbers running
  # apps; GNOME's own Super+N bindings only cover favorites and would shadow it.
  dconf.settings."org/gnome/shell".favorite-apps = [ ];
  dconf.settings."org/gnome/shell/keybindings" = lib.genAttrs
    (map (i: "switch-to-application-${toString i}") (lib.range 1 9)) (_: [ ]);
  # Dash to Dock is only used for Super+N: keep the dock itself out of sight.
  # No intellihide (it shows the dock over an empty desktop), autohide with a
  # pressure barrier too high to trigger, and no dock popup on Super+N.
  dconf.settings."org/gnome/shell/extensions/dash-to-dock" = {
    intellihide = false;
    autohide = true;
    require-pressure-to-show = true;
    pressure-threshold = 100000.0;
    hotkeys-show-dock = false;
    hotkeys-overlay = false;
    show-trash = false;
    show-mounts = false;
    shortcut-timeout = 0.4;
  };
  dconf.settings."org/gnome/desktop/wm/keybindings".always-on-top =
    [ "<Super>t" ];
}
