{den, ...}: {
  # Optional feature groups. A host includes only the groups it needs, so a
  # lightweight machine can leave out ai, applications, creative, development,
  # gaming, or containers entirely.
  den.aspects.base.includes = with den.aspects; [
    ntp
    stevenBlack
    flatpak
    keyring
    bluetooth
    # Audio and its media-key bridge are not tied to a graphical session, so a
    # terminal-only machine still gets them.
    pipewire
    mprisProxy
    scripts
  ];

  # Remote access.
  den.aspects.remote.includes = [den.aspects.sshd];

  # Rootless containers.
  den.aspects.containers.includes = [den.aspects.podman];

  den.aspects.graphical.includes = with den.aspects; [
    (den.batteries.unfree ["joypixels"])
    hyprland
    dms
    dmsgreeter
    theming
    xdgPortal
    fcitx
    folio
    defaultPrograms
  ];

  den.aspects.applications.includes = with den.aspects; [
    (den.batteries.unfree ["spotify"])
    apps
    spotify
    virtManager
  ];

  # Creative applications. Skip this group on a machine that only needs a
  # browser and a terminal.
  den.aspects.creative.includes = [den.aspects.creativeApps];

  # Compilers, interpreters, and package managers for local development.
  den.aspects.development.includes = [den.aspects.devTools];

  den.aspects.shell.includes = with den.aspects; [
    zsh
    nvim
    btop
    ghostty
    yazi
    packages
  ];

  # Local models: llama.cpp behind the router, and the Strata Terminal for
  # one-command setups. Skip this group on machines that cannot run them.
  den.aspects.ai.includes = [den.aspects.llamaCpp den.aspects.strata];

  # Indexed file search for the launcher.
  den.aspects.search.includes = [den.aspects.dsearch];
}
