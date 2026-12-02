{
  den,
  inputs,
  ...
}: {
  den.aspects.noah = {
    includes = [
      # Define the account and its home directory at both levels.
      den.batteries.define-user
      # wheel + networkmanager, matching the groups this desktop expects.
      den.batteries.primary-user
      (den.batteries.user-shell "zsh")
      # Take the homeManager parts of whatever this host includes, so feature
      # selection stays per-host.
      den.batteries.host-aspects
    ];

    homeManager = {
      imports = [
        inputs.spicetify-nix.homeManagerModules.default
        inputs.nixvim.homeModules.nixvim
        inputs.dsearch.homeModules.default
        inputs.dms.homeModules.dank-material-shell
      ];
    };
  };
}
