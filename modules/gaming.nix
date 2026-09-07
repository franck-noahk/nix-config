{ config, pkgs, lib, ... }:

# Deliberately small. Your desktop stays on Bazzite for the next 30 days.
# This exists so the XPS can run something on a plane, and so that by Day 30
# you have real data on whether NixOS could replace the desktop.
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
    gamescopeSession.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud        # overlay: MANGOHUD=1 %command%
    discord
    protonup-qt
    lutris
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
