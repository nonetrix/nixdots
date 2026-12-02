{
  den,
  inputs,
  ...
}: {
  den.aspects.dmsSystem.nixos = {
    config,
    pkgs,
    ...
  }: {
    imports = [inputs.nur.repos.claymorwan.nixosModules.pvpn];

    # Quick Capture plugin dependencies.
    environment.systemPackages = with pkgs; [
      gpu-screen-recorder
      wf-recorder
      ffmpeg
      imagemagick
      img2pdf
      tesseract
      zbar
      procps
      python3
    ];

    # pVPN daemon and pvpnctl, the backend for the Proton VPN plugin.
    programs.pvpn = {
      enable = true;
      users = [config.users.users.noah.name];
    };

    # virtualKeyboard sends real key events through ydotool.
    programs.ydotool.enable = true;
    users.users.noah.extraGroups = ["ydotool"];

    # The pvpnd unit lists /etc/pvpn in ReadWritePaths. systemd fails with
    # 226/NAMESPACE when that directory is missing.
    environment.etc."pvpn/.keep".text = "";
  };
}
