{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.rustdesk = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.services.rustdesk-client;
    virtinput-portal = pkgs.rustPlatform.buildRustPackage rec {
      pname = "virtinput-portal";
      version = "unstable";

      src = pkgs.fetchFromGitHub {
        owner = "NailFec";
        repo = "virtinput-portal";
        rev = "main";
        hash = "sha256-LsxIxH5x81Lhwjv03uftFAf8P9e73oUqtjAry7iD7S0=";
      };

      cargoLock.lockFile = "${src}/Cargo.lock";

      nativeBuildInputs = with pkgs; [pkg-config];

      buildInputs = with pkgs; [
        libei
        libxkbcommon
      ];

      postInstall = ''
        mkdir -p $out/share/xdg-desktop-portal/portals
        cp data/virtinput.portal \
                $out/share/xdg-desktop-portal/portals/

        mkdir -p $out/share/dbus-1/services

        substitute \
                data/org.freedesktop.impl.portal.desktop.virtinput.service \
                $out/share/dbus-1/services/org.freedesktop.impl.portal.desktop.virtinput.service \
                --replace-fail '@BIN@' "$out/bin/virtinput-portal"

        mkdir -p $out/share/systemd/user

        substitute \
                data/virtinput-portal.service \
                $out/share/systemd/user/virtinput-portal.service \
                --replace-fail '%h/.local/bin/virtinput-portal' \
                "$out/bin/virtinput-portal"
      '';

      meta = {
        description = "Wayland virtual input XDG portal backend";
        homepage = "https://github.com/NailFec/virtinput-portal";
        license = lib.licenses.mit;
        platforms = lib.platforms.linux;
      };
    };
  in {
    # options.services.rustdesk-client = {
    #   enable = lib.mkEnableOption "the RustDesk remote desktop client";
    #
    #   package = lib.mkOption {
    #     type = lib.types.package;
    #     default = pkgs.callPackage ./../../recursos/package_rustdeska.nix {};
    #     defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
    #     description = "RustDesk client package to install and run.";
    #   };
    #
    #   enableService = lib.mkOption {
    #     type = lib.types.bool;
    #     default = false;
    #     description = ''
    #       Run rustdesk --service as root at boot for incoming connections.
    #       Leave disabled to install only the graphical client.
    #     '';
    #   };
    #
    #   niri.enable = lib.mkEnableOption ''
    #     PipeWire and the GNOME ScreenCast portal for an existing Niri session
    #   '';
    # };
    #
    # config = lib.mkIf cfg.enable {
    #   environment.systemPackages = [cfg.package];
    #   hardware.graphics.enable = true;
    #
    #   services.pipewire.enable = lib.mkIf cfg.niri.enable true;
    #   security.polkit.enable = lib.mkIf cfg.niri.enable true;
    #   xdg.portal = lib.mkIf cfg.niri.enable {
    #     enable = true;
    #     extraPortals = [
    #       pkgs.xdg-desktop-portal-gnome
    #       pkgs.xdg-desktop-portal-gtk
    #     ];
    #     config.niri.default = lib.mkDefault ["gtk"];
    #     config.niri."org.freedesktop.impl.portal.ScreenCast" = ["gnome"];
    #   };
    #
    #   # The root service injects keyboard/mouse events through uinput on Wayland.
    #   boot.kernelModules = lib.mkIf cfg.enableService ["uinput"];
    #
    #   security.pam.services.rustdesk = lib.mkIf cfg.enableService {};
    #
    #   systemd.services.rustdesk = lib.mkIf cfg.enableService {
    #     description = "RustDesk remote desktop service";
    #     wantedBy = ["multi-user.target"];
    #     after = ["network.target" "systemd-user-sessions.service"];
    #     wants = ["network.target"];
    #     # Keep the NixOS setuid wrappers (sudo/pkexec) and session commands visible.
    #     environment = {
    #       PATH = lib.mkForce "/run/wrappers/bin:/run/current-system/sw/bin";
    #       PULSE_LATENCY_MSEC = "60";
    #       PIPEWIRE_LATENCY = "1024/48000";
    #     };
    #     serviceConfig = {
    #       Type = "simple";
    #       ExecStart = "${cfg.package}/bin/rustdesk --service";
    #       User = "root";
    #       KillMode = "mixed";
    #       TimeoutStopSec = 30;
    #       Restart = "on-failure";
    #       RestartSec = 5;
    #       LimitNOFILE = 100000;
    #     };
    #   };
    # };
    environment.systemPackages = with pkgs;
      [
        rustdesk-flutter
      ]
      ++ [
        virtinput-portal
      ];

    # systemd.user.services.virtinput-portal = {
    #   description = "RemoteDesktop portal backend for Wayland virtual input";
    #
    #   wantedBy = ["default.target"];
    #   after = ["graphical-session.target"];
    #
    #   serviceConfig = {
    #     Type = "simple";
    #     ExecStart = "${virtinput-portal}/bin/virtinput-portal";
    #     Restart = "on-failure";
    #     RestartSec = 2;
    #   };
    #
    #   environment.RUST_LOG = "info";
    # };
    boot.kernelModules = ["uinput"];
    hardware.uinput.enable = true;
    services.udev.extraRules = ''
      KERNEL=="uinput", GROUP="input", TAG+="uaccess"
    '';
    services.rustdesk-server = {
      enable = true;
      # openFirewall = true;
      signal = {
        enable = true;
        # Replace with your public IP or DNS hostname
        relayHosts = [
          "rustdeskruiz.duckdns.org"
        ];
      };
      relay.enable = true;
    };
    networking.firewall = {
      enable = true;

      allowedTCPPorts = [
        21115
        21116
        21117
      ];

      allowedUDPPorts = [
        21116
      ];
    };
  };
}
