{ config, pkgs, lib, ... }:

{
  home.username = "liam";
  home.homeDirectory = "/home/liam";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  # ---------------------------------------------------------------------------
  # git
  # ---------------------------------------------------------------------------
  programs.git = {
    enable = true;
    # The email stays out of this repo, which is mirrored publicly. Set it once
    # per machine (git skips the include while the file is missing):
    #   git config --file ~/.config/git/identity user.email you@example.com
    includes = [{ path = "~/.config/git/identity"; }];
    settings = {
      user.name = "Liam";
      user.useConfigOnly = true; # no email set: refuse to commit, don't guess one
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rebase.autosquash = true;
      diff.algorithm = "histogram";
      merge.conflictstyle = "zdiff3";
      alias = {
        s = "status -sb";
        lg = "log --oneline --graph --decorate --all -20";
        undo = "reset --soft HEAD~1";
        a = "add";
        # "!" runs a shell command; without it git looks for `git bat`. Git starts
        # it at the top of the repo, so go back to the current directory first.
        cat = "!cd \"\${GIT_PREFIX:-.}\" && bat";
      };
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  # ---------------------------------------------------------------------------
  # fish
  # ---------------------------------------------------------------------------
  programs.fish = {
    enable = true;
    shellAbbrs = {
      # NixOS muscle memory — type these until they're automatic.
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos#xps";
      trybuild = "sudo nixos-rebuild test --flake ~/nixos#xps";
      dryrun = "nixos-rebuild dry-activate --flake ~/nixos#xps";
      rollback = "sudo nixos-rebuild switch --rollback";
      gens = "nixos-rebuild list-generations";
      diffgen = "nvd diff /run/current-system /nix/var/nix/profiles/system";
      search = "nix search nixpkgs";
      shell = "nix shell nixpkgs#";
      newproj = "nix flake init -t ~/nixos#"; # see docs/project-templates.md
      gc = "sudo nix-collect-garbage --delete-older-than 21d";

      # everyday
      ll = "eza -lah --git --group-directories-first";
      lt = "eza --tree --level=2";
      g = "git";
      lg = "lazygit";
      xx = "clear";
    };
    interactiveShellInit = ''
      set -g fish_greeting
      zoxide init fish | source

      # sessionizer keybinds (Primeagen-style project picker).
      # Ctrl+F is already forward-char (fish's default emacs binding), so
      # this lives on Ctrl+T (tmux) and Ctrl+H (herdr) instead.
      bind \ct 'tmux-sessionizer; commandline -f repaint'
      bind \ch 'herdr-sessionizer; commandline -f repaint'
    '';
  };

  # Where `dotnet tool install --global` puts its commands.
  home.sessionPath = [ "$HOME/.dotnet/tools" ];

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
      nix_shell.format = "[$symbol$name]($style) ";
      nix_shell.symbol = "❄ ";
    };
  };

  programs.fzf.enable = true;
  programs.zoxide.enable = true;
  programs.bat.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableFishIntegration = true;
  };

  # ---------------------------------------------------------------------------
  # tmux — you'll want this when the WiFi module dies mid-rebuild and you have
  # to SSH in from the desktop.
  # ---------------------------------------------------------------------------
  programs.tmux = {
    enable = true;
    baseIndex = 1;
    escapeTime = 10;
    keyMode = "vi";
    mouse = true;
    prefix = "C-a";
    terminal = "tmux-256color";
  };

  # ---------------------------------------------------------------------------
  # kitty
  # ---------------------------------------------------------------------------
  programs.kitty = {
    enable = true;
    settings = {
      background_opacity = "0.85";
      dynamic_background_opacity = "yes";
    };
    keybindings = {
      # Kitty's default binding for ctrl+shift+h is "browse scrollback in
      # pager", which shadows fish's herdr-sessionizer binding (bound to
      # plain Ctrl+H below, since Ctrl+F is already taken). Redirect it to
      # send the same byte as Ctrl+H instead.
      "ctrl+shift+h" = "send_text all \\x08";
    };
  };

  # ---------------------------------------------------------------------------
  # sessionizer — fuzzy-pick a project dir (searching ~/src, ~/.config, then
  # ~/nixos, in that order) and jump into it. Two flavors, bound above:
  #
  #   Ctrl+T  tmux-sessionizer   attach/create a tmux session named after
  #                              the folder (attaches if it already exists).
  #   Ctrl+H  herdr-sessionizer  focus/create a herdr workspace (+ first tab)
  #                              named after the folder, only from inside an
  #                              existing herdr pane.
  #
  # Both key the session/workspace name off the folder's basename, so
  # re-running on a folder you already opened this way switches to it
  # instead of duplicating it.
  # ---------------------------------------------------------------------------
  home.packages = [
    (pkgs.writeShellApplication {
      name = "tmux-sessionizer";
      runtimeInputs = [ pkgs.fzf pkgs.tmux ];
      text = ''
        search_dirs=("$HOME/src" "$HOME/.config" "$HOME/nixos")

        list_candidates() {
          for d in "''${search_dirs[@]}"; do
            [ -d "$d" ] || continue
            if [ "$d" = "$HOME/nixos" ]; then
              printf '%s\n' "$d"
            else
              find "$d" -mindepth 1 -maxdepth 1 -type d
            fi
          done
        }

        if [ "$#" -eq 1 ]; then
          selected=$1
        else
          selected=$(list_candidates | fzf) || exit 0
        fi
        [ -z "''${selected:-}" ] && exit 0

        session_name=$(basename "$selected" | tr . _)

        if ! tmux has-session -t "=$session_name" 2>/dev/null; then
          tmux new-session -ds "$session_name" -c "$selected"
        fi

        if [ -n "''${TMUX:-}" ]; then
          tmux switch-client -t "=$session_name"
        else
          tmux attach-session -t "=$session_name"
        fi
      '';
    })

    (pkgs.writeShellApplication {
      name = "herdr-sessionizer";
      runtimeInputs = [ pkgs.fzf pkgs.jq ];
      text = ''
        if [ "''${HERDR_ENV:-}" != "1" ]; then
          echo "herdr-sessionizer: not running inside a Herdr-managed pane" >&2
          exit 1
        fi

        search_dirs=("$HOME/src" "$HOME/.config" "$HOME/nixos")

        list_candidates() {
          for d in "''${search_dirs[@]}"; do
            [ -d "$d" ] || continue
            if [ "$d" = "$HOME/nixos" ]; then
              printf '%s\n' "$d"
            else
              find "$d" -mindepth 1 -maxdepth 1 -type d
            fi
          done
        }

        if [ "$#" -eq 1 ]; then
          selected=$1
        else
          selected=$(list_candidates | fzf) || exit 0
        fi
        [ -z "''${selected:-}" ] && exit 0

        label=$(basename "$selected" | tr . _)

        existing_id=$(herdr workspace list | jq -r --arg label "$label" \
          '.result.workspaces[] | select(.label == $label) | .workspace_id' | head -n1)

        if [ -n "$existing_id" ]; then
          herdr workspace focus "$existing_id" >/dev/null
        else
          herdr workspace create --cwd "$selected" --label "$label" --focus >/dev/null
        fi
      '';
    })
  ];

  # ---------------------------------------------------------------------------
  # Directories the plan assumes exist
  # ---------------------------------------------------------------------------
  home.file."src/.keep".text = "";

  # ---------------------------------------------------------------------------
  # Hyprland desktop theming — waybar, wofi, hyprland.lua.
  #
  # These are riced by hand often enough that round-tripping every tweak
  # through a rebuild would be painful, so they're declared as out-of-store
  # symlinks: the real content lives in this repo (home/dotfiles/), tracked
  # and reproducible, but ~/.config/waybar and friends are live symlinks you
  # can edit directly with no rebuild needed to see a change.
  #
  # hyprpaper.conf is deliberately NOT here — waybar's theme-switch.sh
  # rewrites its wallpaper path on every theme change, so it stays a plain
  # mutable file in ~/.config/hypr instead of repo-tracked generated state.
  # ---------------------------------------------------------------------------
  xdg.configFile."waybar".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home/dotfiles/waybar";
  xdg.configFile."wofi".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home/dotfiles/wofi";
  xdg.configFile."hypr/hyprland.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home/dotfiles/hypr/hyprland.lua";
  xdg.configFile."mako".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home/dotfiles/mako";

  # hyprpaper.conf isn't repo-tracked (see above), which means a brand new
  # machine has none at all and hyprpaper starts with nothing to show. Seed
  # a default pointing at the catppuccin wallpaper on first activation only
  # — never overwrites a file that already exists, so this doesn't fight
  # theme-switch.sh's live rewrites on every machine after the first.
  home.activation.hyprpaperDefault = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        HYPRPAPER_CONF="${config.home.homeDirectory}/.config/hypr/hyprpaper.conf"
        if [ ! -e "$HYPRPAPER_CONF" ]; then
          mkdir -p "$(dirname "$HYPRPAPER_CONF")"
          cat > "$HYPRPAPER_CONF" <<EOF
    splash = 0

    wallpaper {
      monitor = eDP-1
      path = ${config.home.homeDirectory}/.config/waybar/themes/catppuccin/backgrounds/1-totoro.webp
      fit_mode = cover
    }
    EOF
        fi
  '';

  # ---------------------------------------------------------------------------
  # GTK theming — Catppuccin Mocha (mauve accent), matching the cursor theme
  # above and the rest of the rice. This is what makes Nemo (mod+E) look like
  # it belongs next to waybar/wofi instead of stock Adwaita.
  #
  # Nautilus deliberately isn't themed this way: it's libadwaita, which
  # ignores gtk-theme entirely (only light/dark + accent color apply), so a
  # real Catppuccin skin only works on GTK3 apps like Nemo.
  # ---------------------------------------------------------------------------
  gtk = {
    enable = true;
    theme = {
      name = "catppuccin-mocha-mauve-standard";
      package = pkgs.catppuccin-gtk.override {
        accents = [ "mauve" ];
        variant = "mocha";
        size = "standard";
      };
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.catppuccin-papirus-folders.override {
        flavor = "mocha";
        accent = "mauve";
      };
    };
    cursorTheme = {
      name = "catppuccin-mocha-dark-cursors";
      package = pkgs.catppuccin-cursors.mochaDark;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };
}
