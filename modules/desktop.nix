{ config, pkgs, lib, ... }:

# GNOME as the boring, reliable daily driver. You have real work to do this
# month and fighting a compositor is not it. Hyprland is available as a second
# session — see modules/hyprland.nix.
{
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.xserver.libinput.enable = true;

  # Optional fine-tuning:
  services.xserver.libinput.touchpad.tapping = false;
  services.xserver.libinput.touchpad.naturalScrolling = false;
  services.xserver.libinput.touchpad.middleEmulation = false;


  # Keyd to swap caps lock & esc no matter the desktop env. 
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main = {
        capslock = "esc";
        esc = "capslock";
      };
    };
  };

  # XPS panels are HiDPI. GNOME's fractional scaling is behind a flag.
  services.desktopManager.gnome.extraGSettingsOverrides = ''
    [org.gnome.mutter]
    experimental-features=['scale-monitor-framebuffer']
  '';

  # Strip the GNOME bundle down to things you'd actually open.
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-maps
    gnome-music
    gnome-contacts
    epiphany
    geary
    totem
    yelp
  ];

  environment.systemPackages = with pkgs; [
    gnome-tweaks
    dconf-editor
    gnomeExtensions.appindicator
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    noto-fonts
    noto-fonts-cjk-sans # you're studying Japanese; you'll want this
    noto-fonts-color-emoji
  ];

  # Flatpak, because some things (Slack, Teams, Bitwarden) are less painful
  # there than packaged. Using it is not cheating.
  services.flatpak.enable = true;
  xdg.portal.enable = true;
}
