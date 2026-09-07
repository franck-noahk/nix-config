{ config, pkgs, lib, ... }:

{

  # ---------------------------------------------------------------------------
  # Common config for all devices
  # ---------------------------------------------------------------------------
imports = [../common.nix];


  # ---------------------------------------------------------------------------
  # Boot
  # ---------------------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 20; # keep 20 rollback targets
  boot.loader.efi.canTouchEfiVariables = true;

  # Newer kernel than 26.05 ships by default. Modern XPS hardware wants it.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "xps";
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
  # Laptop essentials
  # ---------------------------------------------------------------------------
  services.fwupd.enable = true;          # firmware updates: `fwupdmgr update`
  services.power-profiles-daemon.enable = true;
  services.printing.enable = true;
  services.avahi = { enable = true; nssmdns4 = true; openFirewall = true; };
  hardware.bluetooth.enable = true;

  # Fingerprint reader — most XPS units have one. Harmless if yours doesn't.
  services.fprintd.enable = true;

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
  # Remote access to your work laptop (RDP client side)
  # ---------------------------------------------------------------------------
  environment.systemPackages = with pkgs; [
    freerdp        # `xfreerdp3 /v:host /u:user /dynamic-resolution /sound`
    remmina        # GUI wrapper if you want one
    tailscale 
    pkgs.displaylink 
  ];
  services.tailscale.enable = true;

  # ---------------------------------------------------------------------------
  # Firewall
  # ---------------------------------------------------------------------------
  networking.firewall = {
    enable = true;
    # Nothing open by default. You'll open ports deliberately in Week 4 and
    # you'll understand exactly why each one is here.
    allowedTCPPorts = [ ];
  };

  # Never change this after install. It is not a version number, it's a
  # compatibility contract for stateful services.
  system.stateVersion = "26.05";








}
