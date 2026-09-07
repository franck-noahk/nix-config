
{ config, pkgs, ... }:

{
  programs.firefox.enable = true;

  # environment.systemPackages = with pkgs; [
  #   ripgrep
  #   fd
  #   jq
  # ];
}
