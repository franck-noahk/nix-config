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
    userName = "Liam";
    userEmail = "liam@example.invalid";
    delta.enable = true;
    extraConfig = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rebase.autosquash = true;
      diff.algorithm = "histogram";
      merge.conflictstyle = "zdiff3";
    };
    aliases = {
      s = "status -sb";
      lg = "log --oneline --graph --decorate --all -20";
      undo = "reset --soft HEAD~1";
    };
  };

  # ---------------------------------------------------------------------------
  # fish
  # ---------------------------------------------------------------------------
  programs.fish = {
    enable = true;
    shellAbbrs = {
      # NixOS muscle memory — type these until they're automatic.
      rebuild  = "sudo nixos-rebuild switch --flake ~/nixos#xps";
      trybuild = "sudo nixos-rebuild test --flake ~/nixos#xps";
      dryrun   = "nixos-rebuild dry-activate --flake ~/nixos#xps";
      rollback = "sudo nixos-rebuild switch --rollback";
      gens     = "nixos-rebuild list-generations";
      diffgen  = "nvd diff /run/current-system /nix/var/nix/profiles/system";
      search   = "nix search nixpkgs";
      shell    = "nix shell nixpkgs#";
      gc       = "sudo nix-collect-garbage --delete-older-than 21d";

      # everyday
      ll = "eza -lah --git --group-directories-first";
      lt = "eza --tree --level=2";
      g  = "lazygit";
      xx  = "clear";
    };
    interactiveShellInit = ''
      set -g fish_greeting
      zoxide init fish | source
    '';
  };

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
  # Directories the plan assumes exist
  # ---------------------------------------------------------------------------
  home.file."src/.keep".text = "";
}
