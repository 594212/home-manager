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

### Compilers and toolchains

Pick one source per toolchain (Nix, dnf, or a vendor installer) and check what is already installed before adding anything; no duplicates across package managers.

- **C/C++ (strict): not from Nix.** A Nix `clang`/`gcc`/`cmake` can't see Fedora's headers and libs, so every dependency would also have to come from Nix into the home profile. Use dnf (they stay commented out in `home.nix`). Self-contained toolchains like `zig`, `go`, `nodejs` are fine in Nix.
- **Java (less strict):** a JDK is self-contained, so Nix would work for plain Java; it only breaks with native libs (JavaFX, LWJGL/OpenGL, JNI `.so`). Preferred: dnf `java-XX-openjdk-devel`, per-project `JAVA_HOME` via direnv, and build tools from project wrappers (`./gradlew`, `./mvnw`) rather than global gradle/maven. No SDKMAN is installed.
- **Rust: rustup, not Nix.** Toolchains in `~/.rustup` (default is nightly, plus stable), binaries in `~/.cargo/bin` (on `sessionPath`). Update with `rustup update`; cargo-installed tools with `cargo install-update -a`. nvim's `rust_analyzer` uses the rustup one (`installCargo`/`installRustc = false`). Keep `cargo`/`rustc` commented out in `home.nix`.
- **Android/Flutter: outside Nix.** Android Studio in `/opt/android-studio` (its bundled JBR is the JDK Flutter/Gradle use), SDK in `~/android/sdk`, Flutter git checkout in `~/opt/flutter` (update with `flutter upgrade`). `home.nix` only adds their PATH entries and `ANDROID_HOME`/`ANDROID_SDK_ROOT`. Run `flutter doctor -v` before changing this setup.

## Architecture

`flake.nix` defines one output, `homeConfigurations."sul"` (x86_64-linux), composed of five modules:

- `home.nix` — packages, git, helix, lazygit, lazydocker, session vars/paths, and `home.file` links. The raw `elvish/` directory (`rc.elv`) is symlinked into `~/.config` from here rather than generated.
- `shell.nix` — shells (zsh, bash, nushell) and their integrations (zoxide, starship, atuin, fzf, carapace, direnv, yazi, eza, broot), plus tmux and alacritty. Shell aliases are duplicated per shell (and again as functions in `elvish/rc.elv`); keep them in sync when changing one.
- `mpv.nix` — mpv config (binary from dnf) and its key layer: one `keys` list feeds both `input.conf` (bare keys, mpv focused) and global GNOME shortcuts (same keys under the `Ctrl+Super` prefix, sent to mpv via `mpvctl` over the IPC socket).
- `nvim/nixvim.nix` — Neovim via the nixvim home-manager module, based on kickstart.nixvim. Plugins live in `nvim/plugins/*.nix` and are enabled by listing them in the `imports` of `nixvim.nix`; the optional `kickstart/plugins/*` files are toggled by (un)commenting their import lines.
- `inputs.nixvim.homeModules.nixvim` — the nixvim module itself.

`extraSpecialArgs` passes `inputs` and `nixgl` to all modules. `targets.genericLinux.enable` and the `xdg.systemDirs.data` entry are what make Nix-installed apps show up in the desktop environment.

Conventions: podman stands in for docker (`docker` alias, `DOCKER_HOST`, lazydocker compose command); helix (`hx`) is the git/sudo editor. `themes.hx` is a plain list of helix theme names, not a Nix file.
