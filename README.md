# nixos/ — your XPS as a git repo

## What this is

Everything about the machine except your files. Drop this at `~/nixos`, keep it
in git, and the laptop becomes a thing you can diff, revert, and re-create.

## First install (Day 1–2)

1. Boot the NixOS 26.11 minimal or GNOME ISO. Run the graphical installer, pick
   GNOME, **enable disk encryption**, create user `noah`.
2. Reboot into the installed system. Connect WiFi.
3. Get this repo onto the machine:
   ```
   nix shell nixpkgs#git nixpkgs#neovim
   git clone <your-repo> ~/nixos
   ```
4. **Copy your real hardware config over the placeholder** — the one in this
   repo will not boot your machine:
   ```
   sudo cp /etc/nixos/hardware-configuration.nix ~/nixos/hosts/xps/
   ```
5. Build it:
   ```
   sudo nixos-rebuild switch --flake ~/nixos#xps
   ```
6. Commit `flake.lock`. That file is the difference between "reproducible" and
   "probably reproducible."

## The loop you'll run 200 times this month

```
nvim ~/nixos/modules/dev.nix          # change something
sudo nixos-rebuild test --flake ~/nixos#xps    # apply WITHOUT touching boot
# ... it works? ...
sudo nixos-rebuild switch --flake ~/nixos#xps  # make it permanent
git commit -am "add termshark"
```

`test` before `switch`. Always. `test` cannot leave you with an unbootable
machine; `switch` can.

## When you break it

You will. That's fine — this is the whole reason you chose NixOS.

| Situation | Move |
|---|---|
| Rebuild fails to evaluate | Error is in the Nix, not the system. Nothing changed. Read the trace bottom-up. |
| Rebuilt fine, desktop is broken | `sudo nixos-rebuild switch --rollback` |
| Won't boot | Pick an older generation in the systemd-boot menu. Every one is bootable. |
| "What did I actually change?" | `nvd diff /run/booted-system /run/current-system` |
| Store is enormous | `nix-tree` to see why, then `gc` |

## Files

| Path | What |
|---|---|
| `flake.nix` | Inputs, pins, and which modules compose the machine |
| `hosts/xps/configuration.nix` | Boot, user, network, laptop hardware, firewall |
| `hosts/xps/hardware-configuration.nix` | **Placeholder — replace with yours** |
| `modules/desktop.nix` | GNOME, fonts, flatpak |
| `modules/hyprland.nix` | Optional tiling session (Day 5) |
| `modules/dev.nix` | .NET, containers, nix-ld, direnv, Postgres, CLI kit |
| `modules/gaming.nix` | Steam + Proton, deliberately minimal |
| `modules/nvidia.nix` | Only for XPS 15/16 with discrete GPU |
| `templates/` | Starter dev shells for new projects. See [the guide](docs/project-templates.md) |
| `home/noah.nix` | Shell, git, tmux, prompt, aliases |

## Deliberate omissions

Left out so you can add them yourself as challenges — see `../CHALLENGES.md`:

- Secure Boot (`lanzaboote`)
- Impermanence / tmpfs root
- `sops-nix` or `agenix` for secrets
- Btrfs subvolumes + snapshots
- Binary cache (`cachix`) for your own builds
