{den, ...}: {
  den.aspects.kernel.nixos = {
    pkgs,
    config,
    ...
  }: {
    boot.kernelPackages = pkgs.linuxPackages_latest;

    # ddcci_backlight lets brightness-ctrl drive external monitors over DDC/CI.
    boot.extraModulePackages = [config.boot.kernelPackages.ddcci-driver];
    boot.kernelModules = ["i2c-dev" "ddcci_backlight"];
  };
}
