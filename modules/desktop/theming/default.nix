{den, ...}: {
  den.aspects.theming = {
    includes = with den.aspects; [
      stylixTheme
      qtTheme
      omarchyTheme
    ];

    nixos = {lib, ...}: {
      options.nixdots.theme.blur = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether applications blur their backgrounds.";
      };

      config.nixdots.theme.blur = true;
    };
  };
}
