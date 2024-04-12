{pkgs,...}: {
  # Needed for OpenRGB to work

  services.udev.extraRules = (builtins.readFile "${pkgs.openrgb}/lib/udev/rules.d/60-openrgb.rules");

}
