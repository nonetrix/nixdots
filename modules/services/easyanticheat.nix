{
  den,
  inputs,
  ...
}: {
  den.aspects.easyanticheat.nixos = _: {
    imports = [inputs.easyanticheat-eos.nixosModules.default];

    # Installs Epic's Easy Anti-Cheat (EOS) socket and service. The helper
    # Epic's own launcher extracts is captured on the first protected launch,
    # so there is no file to supply and no installer to run.
    services.easyanticheat-eos.enable = true;
  };
}
