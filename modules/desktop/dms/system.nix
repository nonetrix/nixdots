{
  den,
  inputs,
  ...
}: {
  den.aspects.dmsSystem = {
    # Den fans this out once per account on the host, so the virtual
    # keyboard's group lands on every user without naming anyone.
    includes = [den.aspects.dmsUserYdotool];

    nixos = {
      host,
      lib,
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
        users = lib.attrNames host.users;
      };

      # virtualKeyboard sends real key events through ydotool.
      programs.ydotool.enable = true;

      # The pvpnd unit lists /etc/pvpn in ReadWritePaths. systemd fails with
      # 226/NAMESPACE when that directory is missing.
      environment.etc."pvpn/.keep".text = "";
    };
  };

  # Parametric aspect: `user` is a descendant of `host` in the entity schema,
  # so den fans this out once per user of the host the DMS runs on and routes
  # the group onto each of their accounts.
  den.aspects.dmsUserYdotool = {
    host,
    user,
    ...
  }: {
    nixos.users.users.${user.userName}.extraGroups = ["ydotool"];
  };
}
