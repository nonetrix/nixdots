{pkgs, ...}: {
  # Enable deamon needed for virt-manager think VirtualBox
  virtualisation.libvirtd.enable = true;
  programs.dconf.enable = true;
  environment.systemPackages = with pkgs; [virt-manager];
}
