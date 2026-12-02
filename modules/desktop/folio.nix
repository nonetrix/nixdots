{den, ...}: {
  den.aspects.folio.nixos = {
    lib,
    pkgs,
    ...
  }: let
    # No upstream flake and no matching nixpkgs package, so this follows
    # Omarchy's PKGBUILD. fetchFromGitHub hashes the extracted tree, which
    # survives GitHub re-rolling the archive.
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

      # Qt 6.11 removed the QPointF constructor the tests use.
      cmakeFlags = [(lib.cmakeBool "BUILD_TESTING" false)];

      # Folio draws with the system fixed font. Ask for the general font
      # instead so it matches Stylix's sans font. --replace-fail turns an
      # upstream rewrite into a build error instead of a silent fallback.
      postPatch = ''
        substituteInPlace src/theme.cpp \
          --replace-fail 'systemFont(QFontDatabase::FixedFont)' \
          'systemFont(QFontDatabase::GeneralFont)' \
          --replace-fail 'font.setStyleHint(QFont::Monospace);' \
          'font.setStyleHint(QFont::SansSerif);'
      '';

      # Archives, thumbnails, Open With, and the Tailscale plugin call these
      # by name.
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
        # Folio reads the freedesktop .thumbnailer files from XDG_DATA_DIRS.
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
  in {
    environment.systemPackages = [folio];

    # Folio ships a portal and a D-Bus activated chooser, so it can serve
    # Open and Save dialogs. modules/desktop/xdg-portal.nix picks the backend.
    xdg.portal.extraPortals = [folio];
  };
}
