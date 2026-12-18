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
      htop
      fastfetch
    ];

    networking = {
      networkmanager.enable = true;
      hostName = "server";
    };
    #NOTE: openssh
    services.openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PasswordAuthentication = true;
        KbdInteractiveAuthentication = false;
        # PermitRootLogin = "no";
        AllowUsers = ["ruiz"];
      };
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
    security.sudo.wheelNeedsPassword = true;
    services.xserver.enable = false;
    # networking.useDHCP = true;
    services.displayManager.enable = false;

    # Boot without graphical target
    systemd.defaultUnit = "multi-user.target";

    boot.kernelParams = [
      "console=tty0"
      "console=ttyS0,115200n8"
    ];

    systemd.services."serial-getty@ttyS0".enable = true;
    services.xserver.xkb = {
      layout = "latam";
      # variant = "";
      model = "microsoftinet";
    };

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.loader.timeout = 0;
    # boot.loader = {
    #   efi = {
    #     canTouchEfiVariables = true;
    #   };
    #   grub = {
    #     enable = true; #NOTE: si falla algo en boot bien que es aqui
    #     # double-minegrub-theme = {enable = true;};
    #
    #     efiSupport = true;
    #     useOSProber = true;
    #     device = "nodev";
    #   };
    # };
    nix.settings.experimental-features = ["nix-command" "flakes"];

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
