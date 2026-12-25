{
  description = "Flake principal de configuracion Nix general";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix.url = "github:danth/stylix";
    hyprland.url = "github:hyprwm/Hyprland";

    nixpkgs-droid = {
      # TODO: Pinned to specific nixpkgs commit as workaround for nix-community/nix-on-droid#495
      # Issue: "getting pseudoterminal attributes: Permission denied" with nixpkgs after 2026-01-24
      # pin to last working commit instead
      # https://github.com/nix-community/nix-on-droid/issues/495
      url = "github:nixos/nixpkgs/88d3861";
    };
    home-manager-droid = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-droid";
    };
    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/release-24.05";
      inputs.nixpkgs.follows = "nixpkgs-droid";
      inputs.home-manager.follows = "home-manager-droid";
    };

    nvf.url = "github:notashelf/nvf";

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    arduino-nix.url = "github:bouk/arduino-nix";
    arduino-index = {
      url = "github:bouk/arduino-indexes";
      flake = false;
    };

    #NOTE:para roblox
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    #NOTE: flake-parts
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";

    #NOTE: winapps
    winapps = {
      url = "github:winapps-org/winapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #NOTE: sops-nix
    sops-nix.url = "github:Mic92/sops-nix";

    #NOTE: disko, patiticones declarativas
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #NOTE: devenv
    devenv.url = "github:cachix/devenv";

    #NOTE: zen browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        # IMPORTANT: To ensure compatibility with the latest Firefox version, use nixpkgs-unstable.
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    #NOTE: minecraft declarativo
    nixcraft = {
      url = "github:loystonpais/nixcraft";
      inputs.nixpkgs.follows = "nixpkgs"; # Set correct nixpkgs name
    };

    #NOTE: efecto de fondo para terminal
    unimatrix.url = "github:will8211/unimatrix";

    #NOTE: noctalia
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs"; # this line is optional, prevents downloading two versions of nixpkgs but disables cache
    };
    noctalia-official-plugins = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };

    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    #NOTE: termflux
    termflux = {
      url = "github:tndoan/termflux?ref=refs/pull/2/head";
      flake = false;
    };

    #NOTE: yazi plugins
    what-size = {
      url = "github:pirafrank/what-size.yazi";
      flake = false;
    };
    lsblk-mount = {
      url = "github:PHONE1X/lsblk-mount.yazi";
      flake = false;
    };
    fs-usage = {
      url = "github:walldmtd/fs-usage.yazi";
      flake = false;
    };
    yazi-ssh = {
      url = "github:affromero/yazi-ssh.yazi";
      flake = false;
    };
    yazi-service.url = "github:aouerf/yazi-service";
    compress = {
      url = "github:greyxp1/compress.yazi";
      flake = false;
    };
    relative-motions = {
      url = "github:Jormala/relative-motions.yazi";
      flake = false;
    };
    #NOTE: 3d preview yazi does not work
    # f3d-preview = {
    #   url = "github:ruudjhuu/f3d-preview.yazi";
    #   flake = false;
    # };
    office = {
      url = "github:macydnah/office.yazi";
      flake = false;
    };

    #NOTE: terminaleffects
    terminaltexteffects.url = "github:ChrisBuilds/terminaltexteffects";

    #NOTE: vimPlugins not packaged in nixos
    noctalia-nvim = {
      url = "github:keremimo/noctalia.nvim";
      flake = false;
    };

    arduino-nvim = {
      url = "github:yuukiflow/Arduino-Nvim";
      flake = false;
    };
    #NOTE: Jellyfin nixos managed (nixflix)
    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs
.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {
      inherit inputs;
    }
    ({...}: {
      imports = [
        inputs.flake-parts.flakeModules.modules
        inputs.home-manager.flakeModules.home-manager
        inputs.disko.flakeModules.default
        inputs.devenv.flakeModule
        inputs.wrapper-modules.flakeModules.wrappers
        (inputs.import-tree ./flake-parts)
      ];
      systems = ["x86_64-linux" "aarch64-linux"];
    });
}
