{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.server = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.configServer

      self.nixosModules.sops
      self.nixosModules.invidious
      self.nixosModules.searxng
      self.nixosModules.vikunja
      # self.nixosModules.jellyfin

      self.nixosModules.caddy

      self.diskoConfigurations.server
    ];
    specialArgs = {
      isLaptop = false;
    };
  };
}
