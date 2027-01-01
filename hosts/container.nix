{ lib, ... }:

# Adjusts a machine's config to boot in a container, for CI. flake.nix layers
# this on top of each machine's full module list as
# `nixosConfigurations.<machine>-container`, so whatever you add to a machine
# gets built here too.
{
  # No kernel, bootloader or initrd: the container host provides the kernel.
  boot.isContainer = true;
  boot.loader.systemd-boot.enable = lib.mkForce false;

  # The machine's disks don't exist here.
  fileSystems = lib.mkForce { };
  swapDevices = lib.mkForce [ ];

  # No GPU or display, so stop before the GDM login.
  systemd.defaultUnit = lib.mkForce "multi-user.target";

  # Docker bind-mounts its own versions of these files.
  environment.etc.hosts.enable = false;
  environment.etc.hostname.enable = false;
  networking.resolvconf.enable = lib.mkForce false;

  # These need real hardware: a Wi-Fi radio, and the keyboard, which keyd
  # would grab from the host if you ran the container on a real desktop.
  systemd.services.wpa_supplicant.enable = lib.mkForce false;
  services.keyd.enable = lib.mkForce false;

  # NetworkManager ignores Docker's virtual network card, so waiting for it to
  # come online (which Tailscale asks for) always times out and fails.
  systemd.services.NetworkManager-wait-online.enable = lib.mkForce false;

  # The DisplayLink zip sits behind a EULA and has to be added to the Nix store
  # by hand, so CI cannot download it. Leave that driver out.
  services.xserver.videoDrivers = lib.mkForce [ "modesetting" ];
}
