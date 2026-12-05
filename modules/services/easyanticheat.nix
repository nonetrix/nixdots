{
  den,
  inputs,
  ...
}: {
  den.aspects.easyanticheat = {
    includes = [
      # The module wraps Epic's binary, so it is unfree. Adding it here keeps the
      # allowlist in this repo: den builds one predicate from these names, which
      # a predicate inside the module would shadow (taking Spotify with it).
      (den.batteries.unfree ["easyanticheat-eos"])
    ];

    nixos = _: {
      imports = [inputs.easyanticheat-eos.nixosModules.default];

      # Installs Epic's Easy Anti-Cheat (EOS) socket and service. The helper
      # Epic's own launcher extracts is captured on the first protected launch,
      # so there is no file to supply and no installer to run.
      services.easyanticheat-eos.enable = true;
    };
  };
}
