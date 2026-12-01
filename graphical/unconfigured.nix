{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    # A audio settings app in QT
    lxqt.pavucontrol-qt
    # Flash card program
    anki-bin
    # A PDF viewer
    zathura
    # A video player (KDE, mpv-based)
    haruna
    # A archive viewer, might replace
    ark
    # A Minecraft client
    prismlauncher
    # A screen recorder
    obs-studio
    # A art/image editing program
    krita
    # A 3D modeling software with ROCm (Radeon Open Compute platform) support
    pkgsRocm.blender
    # A basic Wayland compositor that can be nested in a already running one, fixes games being weird on Wayland or not liking multiple monitors
    gamescope
    # Screenshotting
    hyprshot
    # Can give game FPS etc.
    mangohud
    # A Epic Games client
    heroic
    # Controls RGB devices e.g. Razer
    openrgb
    # Screenshots but with nice annotations e.g. Text, drawing, bluring etc.
    satty
    # Also does screenshots I guess
    grim
    # Allows for basic selection on a screenshot
    slurp
    # Torrenting for the seveen seas
    qbittorrent
    # A private web browser
    tor-browser
    # Updates Valve Proton and allows for downloading of custom versions
    protonup-qt
    # Game engine editor
    godot_4
    # Allows for tweaks with Valve Proton e.g. Regedit
    protontricks
    # A color picker
    hyprpicker
    # Graphical Neovim client
    neovide
    # Allows for drag and drop from terminal
    ripdrag
    # Tumbnails for KDE stuff
    kdePackages.kio-extras
    ladybird
  ];
}
