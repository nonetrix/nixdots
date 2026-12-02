{den, ...}: {
  den.aspects.yazi.homeManager = {
    programs.yazi = {
      enable = true;
      keymap.mgr.prepend_keymap = [
        {
          on = ["g" "r"];
          run = "shell -- ripdrag %s";
          desc = "Drag the selection with ripdrag";
        }
      ];
    };
  };
}
