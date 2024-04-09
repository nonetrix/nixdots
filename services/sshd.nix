{...}: {
  services.openssh = {
    enable = true;
    listenAddresses = [
      {
        addr = "0.0.0.0";
      }
    ];
  };
}
