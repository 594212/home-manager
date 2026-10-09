# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A standalone (non-NixOS) Home Manager flake for user `sul` on a generic Linux host (Fedora). There is no build system, tests, or linter beyond Nix itself.

## Commands

```sh
home-manager switch --flake .#sul    # build and activate
home-manager build --flake .#sul     # build only (./result), no activation — use to validate changes
nix flake update                     # bump inputs (nixpkgs is nixos-unstable)
nix flake check                      # evaluate the flake
nixfmt <file>.nix                    # formatter in use is nixfmt-classic
```

Flakes only see files tracked by git: a newly created `.nix` file must be `git add`ed before it can be imported, or evaluation fails with "path does not exist".

## Scope policy

Nix/Home Manager is for CLI/TUI apps only. GUI apps are installed with another package manager (e.g. dnf/Flatpak), not added here. Don't add new GUI packages or `programs.*` GUI modules. Alacritty's binary comes from dnf (`package = null`); Nix only manages its config. nixGL is kept commented out in `home.nix` as documentation of the working setup.

## Architecture

`flake.nix` defines one output, `homeConfigurations."sul"` (x86_64-linux), composed of five modules:

- `home.nix` — packages, git, helix, lazygit, lazydocker, session vars/paths, and `home.file` links. The raw `elvish/` directory (`rc.elv`) is symlinked into `~/.config` from here rather than generated.
- `shell.nix` — shells (zsh, bash, nushell) and their integrations (zoxide, starship, atuin, fzf, carapace, direnv, yazi, eza, broot), plus tmux and alacritty. Shell aliases are duplicated per shell (and again as functions in `elvish/rc.elv`); keep them in sync when changing one.
- `mpv.nix` — mpv config (binary from dnf) and its key layer: one `keys` list feeds both `input.conf` (bare keys, mpv focused) and global GNOME shortcuts (same keys under the `Ctrl+Super` prefix, sent to mpv via `mpvctl` over the IPC socket).
- `nvim/nixvim.nix` — Neovim via the nixvim home-manager module, based on kickstart.nixvim. Plugins live in `nvim/plugins/*.nix` and are enabled by listing them in the `imports` of `nixvim.nix`; the optional `kickstart/plugins/*` files are toggled by (un)commenting their import lines.
- `inputs.nixvim.homeModules.nixvim` — the nixvim module itself.

`extraSpecialArgs` passes `inputs` and `nixgl` to all modules. `targets.genericLinux.enable` and the `xdg.systemDirs.data` entry are what make Nix-installed apps show up in the desktop environment.

Conventions: podman stands in for docker (`docker` alias, `DOCKER_HOST`, lazydocker compose command); helix (`hx`) is the git/sudo editor. `themes.hx` is a plain list of helix theme names, not a Nix file.
