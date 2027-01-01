# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

A NixOS 26.11 flake for one real machine (`nixosConfigurations.xps`, x86_64-linux, user `liam`) with home-manager built in as a NixOS module. `gaming-desktop` is a second config that only CI uses so far. On the target machine the repo lives at `~/nixos`, and some config depends on that path (see Dotfiles).

## Commands

Run these on the NixOS machine. `nixos-rebuild` does not work from a macOS checkout.

```bash
nixos-rebuild dry-activate --flake ~/nixos#xps   # build and show what would change
sudo nixos-rebuild test --flake ~/nixos#xps      # apply without adding a boot entry
sudo nixos-rebuild switch --flake ~/nixos#xps    # make permanent
sudo nixos-rebuild switch --rollback             # undo
nixpkgs-fmt <file>                               # formatter installed by modules/dev.nix
```

- Always `test` before `switch`. There is no test suite; a successful `test` rebuild is the check. CI (below) covers evaluation, building, and a container boot, but not hardware or the desktop session.
- With Nix available but no NixOS, this evaluates the config without building it: `nix eval .#nixosConfigurations.xps.config.system.build.toplevel.drvPath`
- Flakes only see git-tracked files, so `git add` new files before rebuilding.
- home-manager has no separate `home-manager switch` step; it activates with the system rebuild.

## Architecture

- `flake.nix` holds the module list. A new file in `modules/` does nothing until it is added there. `modules/nvidia.nix` is deliberately commented out (discrete-GPU models only, and its bus IDs are placeholders).
- `hosts/common.nix` is for config shared across desktops (boot, user, Nix settings, audio, firewall), and is imported by each `hosts/<name>/configuration.nix` rather than by the flake. Laptop-only settings belong in `hosts/xps/configuration.nix`.
- `hosts/gaming-desktop/` loads only `common.nix`, `desktop.nix` and `gaming.nix`, with no home-manager. Its `hardware-configuration.nix` is a placeholder.
- `hosts/xps/hardware-configuration.nix` is generated. Put manual hardware or mount config in `configuration.nix`, as the `/mnt/data` mount does.
- `home/liam.nix` is the user environment: shell, git, terminal, GTK theme, and dotfile links.

Package sources:

- `pkgs.<name>`: the stable 26.11 pin. This is the default.
- `pkgs.unstable.<name>`: nixpkgs-unstable, through an overlay in `flake.nix`.
- `inputs.llm-agents.packages.<system>`: AI CLIs (claude-code, codex, etc.), used in `modules/dev.nix` with numtide's binary cache. The input intentionally has no `nixpkgs.follows`; adding one would change the builds and miss that cache.

Only .NET and a few general tools are installed system-wide. Other project toolchains belong in per-project `nix develop` shells loaded by direnv. `templates/` holds starters for those, exposed as the flake's `templates` output; `docs/project-templates.md` is the user guide, so keep the two in step. Each template pins its own nixpkgs release, which needs bumping along with the system's.

GNOME (`modules/desktop.nix`) and Hyprland (`modules/hyprland.nix`) are both installed and chosen at the GDM login; GNOME is the fallback session. The modules interact: Teams screen sharing in `school.nix` relies on the portal and Wayland settings in `hyprland.nix`.

## CI

`.circleci/config.yml` runs one job per machine (`xps`, `gaming-desktop`). Each evaluates the machine, then builds `nixosConfigurations.<machine>-container` and boots it in Docker with `.circleci/boot-container.sh`, which fails if any systemd unit fails or a listed program is missing.

- Each `-container` output is the machine's full config plus `hosts/container.nix`, so new modules are covered automatically. If a new service needs real hardware and fails in the container, disable it in `hosts/container.nix`, not in the module.
- To test another machine, add it and its `asContainer` output to `flake.nix`, then add a `test-machine` entry to the workflow.
- The `displaylink` video driver is left out there, because its EULA-gated zip can't be downloaded in CI. The real `xps` closure is therefore evaluated but never fully built.
- The git email is not in the repo, because the GitHub mirror is public. `home/liam.nix` includes the untracked `~/.config/git/identity`; the boot test writes that file from the CircleCI project variable `GIT_USER_EMAIL` (a placeholder if unset) and checks that git reads it. Don't pass the email through Nix: that would put it in the world-readable store.
- CircleCI has no Gitea integration, so it runs from a mirror on a supported host, not from the Gitea `origin`.

## Dotfiles and theming

`home/dotfiles/{waybar,wofi,mako}` and `hypr/hyprland.lua` are linked into `~/.config` with `mkOutOfStoreSymlink`, pointing at `~/nixos/home/dotfiles/...`. Edits to them are live without a rebuild (the app may need a reload), and they are not covered by a NixOS rollback.

Theme switching works through a chain of symlinks:

- `waybar/colors.css` → `themes/current/colors.css`, and `themes/current` → the active theme directory. Edit the palette in `themes/<name>/colors.css`, not through `waybar/colors.css`.
- wofi's stylesheet imports waybar's `colors.css`, so it follows the active theme. mako's colors and the GTK theme are hardcoded to Catppuccin Mocha and do not.
- `waybar/scripts/theme-switch.sh <theme>` repoints `themes/current`, restarts waybar, and sets the wallpaper to the first file (sorted) in the theme's `backgrounds/`. `themes/current` is tracked, so switching themes shows up as a git change.
- To add a theme, create `themes/<slug>/` with a `colors.css` that defines the same color names as the others, plus `backgrounds/`. The picker finds it automatically. The scripts read only `colors.css`; `colors.toml` is the source palette, and its generator is not in this repo.
- `~/.config/hypr/hyprpaper.conf` is deliberately untracked because `theme-switch.sh` rewrites it. `home/liam.nix` only seeds it when it is missing.

`hypr/hyprland.lua` is Lua because Hyprland 0.57 dropped the old `hyprland.conf` format; `hyprctl dispatch` takes Lua too, e.g. `hyprctl dispatch 'hl.dsp.exit()'`. Check edits with `Hyprland --verify-config -c <file>`.

`waybar/scripts/keybind-help.sh` builds the keybind cheatsheet from `hyprctl binds -j`, so new binds need no separate documentation, but each needs a `description` (the `bind` helper in `hyprland.lua` takes it as its second argument).

## README caveats

`README.md` is partly out of date: it refers to user `noah` and `home/noah.nix` (now `liam` and `home/liam.nix`), and calls `hardware-configuration.nix` a placeholder although the real one is committed. The `../CHALLENGES.md` it mentions is not in this repo.
