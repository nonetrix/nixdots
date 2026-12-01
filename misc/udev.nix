{pkgs, ...}: {
  # OpenRGB needs its udev rules for the uaccess tags on the I2C/SMBus and hidraw
  # devices it talks to. The package ships them in lib/udev/rules.d, and udev's
  # own module symlinks that directory's *.rules into /etc/udev/rules.d, so
  # listing the package keeps the rules in sync with it. Reading the file into
  # extraRules instead copied the rules' text into the config and left a
  # duplicate 99-local.rules-style file that upstream updates never reached.
  services.udev.packages = [pkgs.openrgb];
}
