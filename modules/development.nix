{den, ...}: {
  den.aspects.devTools.homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      nodejs
      bun
      pnpm
      python3
      uv
      rustc
      cargo
      rustfmt
      clippy
      rust-analyzer
      go
      gcc
      clang-tools
      gnumake
      cmake
      ninja
      pkg-config
      gdb
      sqlite
    ];
  };
}
