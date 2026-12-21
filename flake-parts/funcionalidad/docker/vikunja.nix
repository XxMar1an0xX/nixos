{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.vikunja = {
    pkgs,
    lib,
    ...
  }: {
    containers.searxng = {
      forwardPorts = [
        {
          protocol = "tcp";
          hostPort = 3456;
          containerPort = 3456;
        }
      ];
      autoStart = true;
      privateNetwork = true;
      restartIfChanged = true;
      hostAddress = "12.100.0.1";
      localAddress = "12.100.0.2";
      extraFlags = [
        "--system-call-filter=bpf"
      ];

      config = {
        services.mysql = {
          enable = true;
          package = pkgs.mariadb;
        };
        services.vikunja = {
          enable = true;
          frontendScheme = "https";
          port = 3456;
          frontendHostname = "taskyruiz.duckdns.org";
          database.type = "sqlite";
          settings = {
            service = {
              service = {
                publicurl = "https://taskyruiz.duckdns.org";
                enablecaldav = true;
              };
            };
          };
        };
        networking.firewall.allowedTCPPorts = [3456];
        system.stateVersion = "26.11";
      };
    };
  };
}
