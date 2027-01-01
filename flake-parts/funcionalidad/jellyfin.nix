{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.jellyfin = {...}: {
    containers.jellyfin = {
      forwardPorts = [
        {
          protocol = "tcp";
          hostPort = 8096;
          containerPort = 8096;
        }
        {
          protocol = "tcp";
          hostPort = 8920;
          containerPort = 8920;
        }
      ];
      autoStart = true;
      privateNetwork = true;
      restartIfChanged = true;
      hostAddress = "13.100.0.1";
      localAddress = "13.100.0.2";
      extraFlags = [
        "--system-call-filter=bpf"
      ];

      config = {
        imports = [
          inputs.nixflix.nixosModules.default
        ];
        nixflix = {
          enable = true;
          mediaDir = "/data/media";
          stateDir = "/data/.state";
          postgres.enable = true;
          jellyfin = {
            enable = true;
            # network.internalHttpPort = 8000;
            openFirewall = true;
            # apiKey = {_secret = config.sops.secrets."jellyfin/api_key".path;};
            apiKey = "986b51f035ac2c36e0a753c3f73de0c7";
            users.admin = {
              policy.isAdministrator = true;
              # password = {_secret = config.sops.secrets."jellyfin/admin_password".path;};
              password = "hola";
            };
          };
        };
        system.stateVersion = "26.11";
      };
    };
    systemd.services."container@jellyfin".unitConfig.RequiresMountsFor = "/var/lib/nixos-containers/jellyfin/data/media";
    #NOTE: jellyfin local host
    # http://localhost:8096/
    # services.jellyfin = {
    #   enable = true;
    #   openFirewall = true;
    # };
  };
}
