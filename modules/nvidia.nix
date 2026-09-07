{ config, pkgs, lib, ... }:

# ONLY import this if your XPS has a discrete NVIDIA GPU (XPS 15/16 with an
# RTX). Intel-only models must NOT import it.
#
# Check first:  lspci | grep -Ei 'vga|3d'
{
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;   # needed for PRIME offload
    open = true;                          # open kernel modules; Turing+ only
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;   # gives you `nvidia-offload <cmd>`
      };
      # CHALLENGE: these two are WRONG for your machine. Find the real values:
      #   lspci | grep -Ei 'vga|3d'
      # then convert e.g. "00:02.0" -> "PCI:0:2:0" and "01:00.0" -> "PCI:1:0:0"
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # You debugged a VIDEO_TDR_FAILURE / nvlddmkm.sys D3 power-state bug on the
  # RTX 50-series work ThinkPad. The Linux analogue lives here — if you get
  # black screens on resume, this is the first knob:
  #   hardware.nvidia.powerManagement.finegrained = false;
}
