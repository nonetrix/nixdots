{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    duckstation
    pcsx2
    rpcs3
    ppsspp
    mupen64plus
    dolphin
    cemu
    sameboy
    mgba
    snes9x
    melonDS
    mednafen
    flycast
    ares
    xemu
  ];
}
