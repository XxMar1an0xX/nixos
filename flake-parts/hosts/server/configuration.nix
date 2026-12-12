{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.configServer = {
    config,
    pkgs,
    lib,
    ...
  }: {
    environment.systemPackages = with pkgs; [
      yazi
      vim
    ];

    networking.networkmanager.enable = true;
    #NOTE: openssh
    services.openssh = {
      enable = true;
      openFirewall = true;
      # settings = {
      # };
    };
    #NOTE: usuario
    users.users.ruiz = {
      isNormalUser = true;
      initialPassword = "atom";
      extraGroups = ["wheel"]; # Enable ‘sudo’ for the user.
      packages = with pkgs; [
        tree
      ];
    };
    services.xserver.xkb = {
      layout = "latam";
      # variant = "";
      model = "microsoftinet";
    };

    boot.loader.grub = {
      enable = true;
      device = "/dev/disk/by-id/ata-ST500LT012-1DG142_WBYAEX1H";
    };

    system.stateVersion = "26.05"; # Did you read the comment?

    #NOTE: reemplazo por hardware nix
    boot.initrd.availableKernelModules = ["xhci_pci" "ehci_pci" "ahci" "sd_mod"];
    boot.initrd.kernelModules = [];
    boot.kernelModules = ["kvm-intel"];
    boot.extraModulePackages = [];
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
