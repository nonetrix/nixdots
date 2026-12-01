{pkgs, ...}: {
  environment.systemPackages = [
    # Chromium-based browser with sane defaults. The NUR package handles the
    # libEGL/libvnd setup needed for GPU acceleration on NixOS.
    pkgs.nur.repos.bandithedoge.helium-bin
    # Image viewer
    pkgs.imv
    # Code editor
    pkgs.zed-editor
  ];
}
