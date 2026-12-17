{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.laptop = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      {
        _module.args = {
          isLaptop = true;
        };
      }
      self.nixosModules.configLaptop
      self.nixosModules.bootMenu
      self.nixosModules.SDDM
      # self.nixosModules.stylix
      self.nixosModules.juegos
      self.nixosModules.laptopTweaks
      self.nixosModules.hardwareTweaks
      self.nixosModules.esenciales
      self.nixosModules.limpieza
      self.nixosModules.winapps
      self.nixosModules.sops
      self.nixosModules.commonconfig
      self.nixosModules.ssh

      # self.nixosModules.invidious
      # self.nixosModules.searxng
      # self.nixosModules.caddy
      # (
      #   {pkgs, ...}: {
      #     boot.loader.grub.double-minegrub-theme = {
      #       enable = true;
      #     };
      #     services.rustdesk-client = {
      #       enable = true;
      #     };
      #   }
      # )
      # self.nixosModules.vikunja
      self.diskoConfigurations.laptop
      inputs.nixos-hardware.nixosModules.lenovo-thinkpad-l480
    ];
    specialArgs = {
      isLaptop = true;
    };
  };
}
