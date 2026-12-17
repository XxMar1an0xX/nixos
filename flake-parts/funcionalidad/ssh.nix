{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.ssh = {pkgs, ...}: {
    services.openssh = {
      enable = true;
      openFirewall = true;
      startWhenNeeded = true;
      enableRecommendedAlgorithms = true;
    };
  };
}
