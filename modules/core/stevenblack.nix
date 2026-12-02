{
  den,
  inputs,
  ...
}: {
  den.aspects.stevenBlack.nixos = {
    imports = [inputs.hosts.nixosModule];

    networking.stevenBlackHosts = {
      enable = true;
      blockFakenews = false;
      blockGambling = true;
      blockPorn = false;
      blockSocial = false;
    };
  };
}
