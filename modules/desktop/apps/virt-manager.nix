{den, ...}: {
  den.aspects.virtManager.nixos = {pkgs, ...}: {
    virtualisation.libvirtd.enable = true;
    programs.dconf.enable = true;
    environment.systemPackages = [pkgs.virt-manager];
  };
}
