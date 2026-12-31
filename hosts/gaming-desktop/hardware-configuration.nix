# PLACEHOLDER so the config evaluates. It will not boot a real machine: replace
# it with the output of `nixos-generate-config`.
{
  fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
  fileSystems."/boot" = { device = "/dev/disk/by-label/BOOT"; fsType = "vfat"; };

  nixpkgs.hostPlatform = "x86_64-linux";
}
