{ config, pkgs, ... }:

# Shared by every desktop and laptop. Each host imports this from its
# configuration.nix and adds its own hostname, hardware and stateVersion.
{
  # ---------------------------------------------------------------------------
  # Boot
  # ---------------------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 20; # keep 20 rollback targets
  boot.loader.efi.canTouchEfiVariables = true;

  # Newer kernel than 26.05 ships by default. Recent hardware wants it.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.networkmanager.enable = true;

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # ---------------------------------------------------------------------------
  # Nix itself
  # ---------------------------------------------------------------------------
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    # You will fill the store with garbage this month. This keeps it survivable.
    trusted-users = [ "root" "@wheel" ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 21d";
  };

  nixpkgs.config.allowUnfree = true;

  # ---------------------------------------------------------------------------
  # User
  # ---------------------------------------------------------------------------
  users.users.liam = {
    isNormalUser = true;
    description = "Liam";
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "docker" "dialout" ];
    shell = pkgs.fish;
  };
  programs.fish.enable = true;

  # ---------------------------------------------------------------------------
  # Desktop essentials
  # ---------------------------------------------------------------------------
  services.fwupd.enable = true;          # firmware updates: `fwupdmgr update`
  services.printing.enable = true;
  services.avahi = { enable = true; nssmdns4 = true; openFirewall = true; };
  hardware.bluetooth.enable = true;

  # ---------------------------------------------------------------------------
  # Audio
  # ---------------------------------------------------------------------------
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ---------------------------------------------------------------------------
  # Firewall
  # ---------------------------------------------------------------------------
  networking.firewall = {
    enable = true;
    # Nothing open by default. You'll open ports deliberately in Week 4 and
    # you'll understand exactly why each one is here.
    allowedTCPPorts = [ ];
  };

  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    obsidian
  ];
}
