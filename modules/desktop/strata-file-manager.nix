{
  den,
  inputs,
  ...
}: {
  den.aspects.strataFileManager.nixos = {pkgs, ...}: let
    strata = inputs.strataFileManager.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    # The FileManager1 service answers "Open file location" from browsers and
    # other applications. It is a session-bus activation file, so it reaches
    # the bus through the profile's share/dbus-1/services rather than through
    # services.dbus.packages, which configures the system bus.
    environment.systemPackages = [strata strata.fileManagerService];

    # Trash and sftp://, smb:// and WebDAV locations go through GVfs. udisks2
    # backs the Devices sidebar and mounting removable drives.
    services.gvfs.enable = true;
    services.udisks2.enable = true;

    # The Nix package builds with runtime installers disabled and ships these
    # files itself, so their paths follow updates and rebuilds.
    # modules/desktop/xdg-portal.nix picks the backends.
    xdg.portal.extraPortals = [strata.fileChooserPortal];
  };
}
