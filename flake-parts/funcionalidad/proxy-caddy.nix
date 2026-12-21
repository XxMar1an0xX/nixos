{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.caddy = {pkgs, ...}: {
    #NOTE: porfavor revisa bien las regras de "port forwarding" o equivalente en el router perdi 2 dias de mi vida porque puse 433 en vez de 443
    networking.firewall = {
      allowedTCPPorts = [
        80
        443
      ];
      enable = true;
    };
    security.acme = {
      acceptTerms = true;
      defaults = {
        email = "frodoepifanio@protonmail.com";
      };
    };

    environment.systemPackages = with pkgs; [
      nss
    ];
    services.caddy = {
      enable = true;
      virtualHosts = {
        # ":80".extraConfig = ''
        #   reverse_proxy 127.0.0.1:3000
        # '';
        "invidiousruiz.duckdns.org" = {
          extraConfig = ''
            reverse_proxy 10.100.0.2:3000
          '';
        };
        "searchruiz.duckdns.org" = {
          extraConfig = ''
            reverse_proxy 11.100.0.2:5050
          '';
        };
        "taskyruiz.duckdns.org" = {
          extraConfig = ''
            reverse_proxy 12.100.0.2:3456
          '';
        };
        # "rustdeskruiz.duckdns.org" = {
        #   extraConfig = ''
        #     reverse_proxy 127.0.0.1:21117
        #   '';
        # };
        #NOTE: esto es exclusivo de laptop
        # "148.222.222.148" = {
        #   extraConfig = ''
        #     reverse_proxy 127.0.0.1:3456
        #   '';
        # };
      };
    };
    # services.nginx = {
    #   enable = true;
    #
    #   #NOTE: por alguna razon romple invidious
    #   # recommendedProxySettings = true;
    #
    #   virtualHosts."invidious.local" = {
    #     # enableACME = true;
    #     # forceSSL = true;
    #     listen = [
    #       {
    #         addr = "0.0.0.0";
    #         port = 80;
    #       }
    #     ];
    #
    #     locations."/" = {
    #       proxyPass = "http://127.0.0.1:3000";
    #       # proxyWebsockets = true;
    #
    #       extraConfig = ''
    #         # proxy_pass http://127.0.0.1:3000;
    #         # Needed for alternative domains to work, check Invidious `config.example.yml`
    #         # file to get more details on how it works.
    #         proxy_set_header X-Forwarded-Host $host;
    #         proxy_http_version 1.1;     # to keep alive
    #         proxy_set_header Connection ""; # to keep alive
    #       '';
    #     };
    #   };
    # };
    # networking.hosts = {
    #   "127.0.0.1" = ["localhost"];
    #   # "192.168.0.2" = ["fileserver.local" "nameserver.local"];
    #   "::1" = ["localhost"];
    #   "192.168.0.10" = ["aottr.local"];
    # };
  };
}
