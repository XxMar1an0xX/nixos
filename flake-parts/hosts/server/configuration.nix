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
      # yazi
      vim
      htop
      btop
      fastfetch
      ethtool
    ];

    networking = {
      networkmanager.enable = true;
      hostName = "server";
      firewall.checkReversePath = "loose";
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
      # openssh.authorizedKeys = [];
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
    #NOTE: intel related stuff
    # CPU frequency management
    powerManagement.cpuFreqGovernor = "performance";

    #NOTE: boot
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.loader.timeout = 0;
    nix.settings.experimental-features = ["nix-command" "flakes"];

    system.stateVersion = "26.05"; # Did you read the comment?

    #NOTE: idk if neccesary (para las cosas en containers)
    networking.nat = {
      enable = true;
      internalInterfaces = [
        "ve-+"
      ];
      externalInterface = "enp6s0";
    };
    networking.nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];

    #NOTE: Actualizar ip publica de duckdns cuando cambie
    systemd.services.duckdns = {
      description = "Update DuckDNS dynamic IP";

      serviceConfig = {
        Type = "oneshot";
        EnvironmentFile = "/etc/duckdns/duckdns.env";

        ExecStart = pkgs.writeShellScript "duckdns-update" ''
          set -eu

          response=$(${pkgs.curl}/bin/curl \
            --fail \
            --silent \
            --show-error \
            --get \
            --data-urlencode "domains=ruizprueba.duckdns.org" \
            --data-urlencode "token=14cc6bfd-ea80-4988-ac6d-38745022ad8b" \
            --data-urlencode "verbose=true" \
            https://www.duckdns.org/update)

          echo "$response"

          if ! echo "$response" | ${pkgs.gnugrep}/bin/grep -q '^OK$'; then
            echo "DuckDNS update failed"
            exit 1
          fi
        '';
      };
    };

    systemd.timers.duckdns = {
      description = "Update DuckDNS every 5 minutes";

      wantedBy = ["timers.target"];

      timerConfig = {
        OnBootSec = "1min";
        OnUnitActiveSec = "5min";
        Unit = "duckdns.service";
      };
    };

    #NOTE: reemplazo por hardware nix
    boot.initrd.availableKernelModules = ["xhci_pci" "ehci_pci" "ahci" "sd_mod"];
    boot.initrd.kernelModules = [];
    boot.kernelModules = [
      "kvm-intel"
      "coretemp"
      "intel_iommu=on"
    ];
    boot.extraModulePackages = [];
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.enableRedistributableFirmware = true;
    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
