{config, lib, pkgs, ...}: let
  global = import ../global-var.nix;

  # No upstream flake and no nixpkgs package (nixpkgs' `folio` is an unrelated
  # GNOME notes app), so this mirrors Omarchy's PKGBUILD. fetchFromGitHub hashes
  # the extracted tree, not the tarball, so a re-rolled GitHub archive can't
  # invalidate the pin the way a fetchurl hash does.
  folio = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "folio";
    version = "0.7.6";

    src = pkgs.fetchFromGitHub {
      owner = "omacom";
      repo = "folio";
      tag = "v${finalAttrs.version}";
      hash = "sha256-m9kXRc9UgAb0SsiVSBZWgOfauaEJAFGxcXoq5PnEJQg=";
    };

    nativeBuildInputs = [
      pkgs.cmake
      pkgs.pkg-config
      pkgs.qt6.wrapQtAppsHook
    ];

    buildInputs =
      (with pkgs.qt6; [
        qtbase
        qtdeclarative
        qtimageformats
        qtmultimedia
        qtsvg
        qtwayland
        # QtQuick.Pdf, for PDF previews.
        qtwebengine
      ])
      ++ [
        pkgs.glib
        pkgs.zlib
      ];

    # The tests build a QDragEnterEvent from a QPointF, which Qt 6.11+ no
    # longer has a constructor for, so they don't compile.
    cmakeFlags = [(lib.cmakeBool "BUILD_TESTING" false)];

    # Folio draws its whole UI in the fixed (monospace) font: theme.cpp takes
    # QFontDatabase::systemFont(FixedFont), and neither colors.toml nor
    # shell.toml has a font-family key (shell.toml only carries [font]
    # base-size). Ask for the general font instead, which is Stylix's sans
    # font, so this change stays inside Folio and leaves the system's
    # monospace alone. --replace-fail turns an upstream rewrite into a build
    # error rather than a silent fallback to monospace.
    postPatch = ''
      substituteInPlace src/theme.cpp \
        --replace-fail 'systemFont(QFontDatabase::FixedFont)' \
        'systemFont(QFontDatabase::GeneralFont)' \
        --replace-fail 'font.setStyleHint(QFont::Monospace);' \
        'font.setStyleHint(QFont::SansSerif);'
    '';

    # Archives, thumbnails, Open With and the Tailscale plugin run these by name.
    qtWrapperArgs = [
      "--suffix PATH : ${
        lib.makeBinPath (with pkgs; [
          libarchive
          poppler-utils
          ffmpegthumbnailer
          jq
          xdg-utils
        ])
      }"
      # Folio doesn't call ffmpegthumbnailer directly: it reads the freedesktop
      # .thumbnailer files under XDG_DATA_DIRS and runs their Exec. On Arch that
      # file is in /usr/share/thumbnailers, but here it sits in a store path
      # nothing else points at, so no video type has a thumbnailer at all.
      "--prefix XDG_DATA_DIRS : ${pkgs.ffmpegthumbnailer}/share"
    ];

    meta = {
      description = "Omarchy's keyboard-first file manager";
      homepage = "https://github.com/omacom/folio";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
      mainProgram = "folio";
    };
  });

  colors = config.lib.stylix.colors;

  # Folio's base text is 13px at scale 1.0 and shell.toml's base-size is in
  # pixels (scale = base-size / 12), while Stylix sizes are in points, which Qt
  # renders at 4/3 pixels each. Writing the point size straight in made Folio's
  # text ~20% smaller than every other app.
  baseSize = let
    points = config.stylix.fonts.sizes.applications;
  in
    toString (builtins.floor (points * 16.0 / 13.0 + 0.5));

  # Folio ignores Qt and KDE theming: it reads Omarchy's own theme file at
  # ~/.local/state/omarchy/current/theme/colors.toml, as `name = "#rrggbb"`
  # keys, and only reads "mode" to detect a light theme.
  omarchyColors = {
    # base16 runs dark to light, so the darkest surface is "dark_background".
    dark_background = colors.base00;
    background = colors.base01;
    lighter_background = colors.base02;
    foreground = colors.base04;
    bright_foreground = colors.base06;
    # The same blue Stylix uses for selections and focus in the KDE scheme.
    accent = colors.base0D;
    red = colors.base08;
    orange = colors.base09;
    yellow = colors.base0A;
    blue = colors.base0D;
    magenta = colors.base0E;
    cyan = colors.base0C;
  };
in {
  environment.systemPackages = [folio];

  # folio ships share/xdg-desktop-portal/portals/folio.portal plus the D-Bus
  # activated `folio chooser`, so it can serve apps' Open and Save dialogs.
  # Which backend answers FileChooser is set in services/xdg-portal.nix.
  xdg.portal.extraPortals = [folio];

  home-manager.users.${global.username} = {
    xdg.stateFile."omarchy/current/theme/colors.toml".text = ''
      # Generated from the Stylix palette; Folio reads Omarchy's colors.toml.
      ${lib.generators.toKeyValue {
        mkKeyValue = key: value: ''${key} = "#${value}"'';
      } omarchyColors}
      mode = "dark"
    '';

    # Omarchy's shell text size. Without it Folio derives its scale from the
    # system fixed font, and `folio chooser` starts with
    # QT_QPA_PLATFORMTHEME=generic (so the portal start-up can't deadlock on
    # the platform theme), which measures a different font than the windowed
    # app — the picker then draws at a different size than the file manager.
    # This also overrides the xdg-desktop-portal text scale the picker can't
    # read, so both modes agree.
    xdg.stateFile."omarchy/current/theme/shell.toml".text = ''
      [font]
      base-size = ${baseSize}
    '';
  };
}
