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

    # OS-level account settings. Den's `user` class routes these to
    # users.users.<userName> on whatever host this user lives, so no feature
    # module needs to know the name.
    user.extraGroups = ["video" "audio"];

    homeManager = {
      imports = [
        inputs.spicetify-nix.homeManagerModules.default
        inputs.nixvim.homeModules.nixvim
        inputs.dsearch.homeModules.default
        inputs.dms.homeModules.dank-material-shell
        inputs.pods.homeManagerModules.default
      ];
    };
  };
}
