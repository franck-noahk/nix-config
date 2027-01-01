{
  description = "Liam's XPS — NixOS 26.11. Your machine, as a git repo.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    llm-agents.url = "github:numtide/llm-agents.nix";

    # Unstable, available as pkgs-unstable for things you want fresher than 26.11.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Hardware quirk modules. See CHALLENGE 1.1 in ../CHALLENGES.md — find your
    # exact XPS model here before you settle for the generic ones.
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, nixos-hardware, llm-agents, ... }@inputs:
    let
      system = "x86_64-linux";

      # Overlay that exposes `pkgs.unstable.<name>` inside every module.
      overlay-unstable = final: prev: {
        unstable = import nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        };
      };

      # The same machine, minus the parts that need real hardware. CI builds
      # these and boots them in containers (.circleci/config.yml).
      asContainer = machine: machine.extendModules {
        modules = [ ./hosts/container.nix ];
      };
    in
    {
      # Starter dev shells: `nix flake init -t ~/nixos#rust`. How to use and add
      # them: docs/project-templates.md.
      templates = {
        dotnet = { path = ./templates/dotnet; description = ".NET 10 SDK"; };
        go = { path = ./templates/go; description = "Go, gopls, delve"; };
        python = { path = ./templates/python; description = "Python 3, uv, ruff"; };
        rust = { path = ./templates/rust; description = "Rust with clippy and rust-analyzer"; };
      };

      nixosConfigurations.xps = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          # ---- hardware -------------------------------------------------
          # Generated on install by `nixos-generate-config`. Copy the real one
          # from /etc/nixos/hardware-configuration.nix over the placeholder.
          ./hosts/xps/hardware-configuration.nix

          # Generic laptop quirks that apply to every modern XPS.
          nixos-hardware.nixosModules.common-cpu-intel
          nixos-hardware.nixosModules.common-pc-laptop
          nixos-hardware.nixosModules.common-pc-laptop-ssd

          # CHALLENGE 1.1: if nixos-hardware has a module for your exact model
          # (e.g. dell-xps-13-9370, dell-xps-15-9500), add it above and delete
          # whichever generic ones it supersedes. Search:
          #   nix flake show github:NixOS/nixos-hardware | grep -i xps

          # ---- this machine ---------------------------------------------
          ./hosts/xps/configuration.nix
          ./modules/desktop.nix
          ./modules/dev.nix
          ./modules/gaming.nix
          ./modules/hyprland.nix # <- Day 5. Uncomment when you're ready.
          ./modules/school.nix
          # ./modules/nvidia.nix     # <- Only if your XPS has a discrete GPU.

          { nixpkgs.overlays = [ overlay-unstable ]; }

          # ---- user environment -----------------------------------------
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.liam = import ./home/liam.nix;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
        ];
      };

      # Not installed anywhere yet. See hosts/gaming-desktop/configuration.nix.
      nixosConfigurations.gaming-desktop = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/gaming-desktop/hardware-configuration.nix
          ./hosts/gaming-desktop/configuration.nix
          ./modules/desktop.nix
          ./modules/gaming.nix
        ];
      };

      nixosConfigurations.xps-container = asContainer self.nixosConfigurations.xps;
      nixosConfigurations.gaming-desktop-container = asContainer self.nixosConfigurations.gaming-desktop;
    };
}
