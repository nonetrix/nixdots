{
  den,
  inputs,
  ...
}: {
  den.aspects.easyanticheat = {
    includes = [
      # Epic's binary is unfree. The module never grants that itself, so the
      # allowlist lives here with the rest of this repo's unfree packages.
      (den.batteries.unfree ["easyanticheat-eos"])
    ];

    nixos = _: {
      imports = [inputs.easyanticheat-eos.nixosModules.default];

      # Installs Epic's Easy Anti-Cheat (EOS) socket and service. The module
      # brings the binary itself, pinned by hash.
      services.easyanticheat-eos.enable = true;
    };
  };
}
