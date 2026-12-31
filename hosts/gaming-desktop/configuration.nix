{ ... }:

# A desktop for games: the shared base plus the GNOME and gaming modules that
# flake.nix adds. No development, school or Hyprland modules, and no
# home-manager.
#
# Nobody runs this yet; it exists so CI can test the combination. To install it,
# replace hardware-configuration.nix with the generated one and add the GPU
# driver (modules/nvidia.nix is written for laptops with two GPUs).
{
  imports = [ ../common.nix ];

  networking.hostName = "gaming-desktop";

  # Set this to the release you install with, then never change it.
  system.stateVersion = "26.05";
}
