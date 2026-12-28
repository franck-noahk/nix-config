{ config, pkgs, lib, ... }:

# Day 5+. Import this from flake.nix and rebuild. GDM will offer "Hyprland"
# as a session choice at login — GNOME stays as your escape hatch.
#
# This is deliberately minimal. Your job is to fill it in. That's the point.
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  environment.systemPackages = with pkgs; [
    catppuccin-cursors.mochaDark
    kitty
    wofi
    waybar          # status bar
    wofi            # launcher
    mako            # notifications
    libnotify       # notify-send, used by volume-notify.sh
    nemo            # file manager, bound to mod+E in hyprland.conf
    hyprpaper       # wallpaper
    hyprlock        # screen lock
    hypridle        # idle daemon
    grim slurp      # screenshots
    wl-clipboard
    brightnessctl
    playerctl
    networkmanagerapplet  # nm-connection-editor, used by waybar's network module on-click
  ];


  # Wayland-native app hints
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";   # Chromium/Electron on native Wayland
  };

  security.polkit.enable = true;

  # Screen-share portal for Hyprland (GNOME's portal in desktop.nix doesn't
  # cover this session). Needed for Teams calls — see modules/school.nix.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };
} 
