{
  den,
  inputs,
  ...
}: {
  den.aspects.luciole.nixos = {pkgs, ...}: let
    luciole = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    imports = [inputs.luciole.nixosModules.default];

    programs.luciole = {
      enable = true;
      package = luciole;
    };

    # Trash and sftp://, smb:// and WebDAV locations go through GVfs.
    services.gvfs.enable = true;

    # Luciole ships a portal and a D-Bus activated chooser, so it can serve
    # Open and Save dialogs. modules/desktop/xdg-portal.nix picks the backend.
    xdg.portal.extraPortals = [luciole];
  };
}
