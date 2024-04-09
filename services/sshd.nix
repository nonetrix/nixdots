{...}: {
  # TODO: Find out why I cannot login from my phone with Terrmux
  services.openssh = {
    enable = true;
    listenAddresses = [
      {
        addr = "0.0.0.0";
      }
    ];
  };
}
