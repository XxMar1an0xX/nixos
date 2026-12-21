{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.searxng = {pkgs, ...}: {
    containers.searxng = {
      forwardPorts = [
        {
          protocol = "tcp";
          hostPort = 5050;
          containerPort = 5050;
        }
      ];
      autoStart = true;
      privateNetwork = true;
      restartIfChanged = true;
      hostAddress = "11.100.0.1";
      localAddress = "11.100.0.2";
      extraFlags = [
        "--system-call-filter=bpf"
      ];

      config = {
        #NOTE: searxng estara disponible en:
        # http://127.0.0.1:5050/
        environment.systemPackages = with pkgs; [
          searxng
        ];
        services.searx = {
          enable = true;
          # redisCreateLocally = true;
          # openFirewall = true;

          settings = {
            server = {
              # bind_address = "127.0.0.1";
              port = 5050;
              secret_key = "holabb";
            };
            general = {
              enable_metrics = true;
            };
            ui = {
              # default_locale = "all";
              hotkeys = "vim";
              query_in_title = false;
              url_formatting = "pretty";
              infinite_sroll = true;
              results_on_new_tab = true;
            };
            search = {
              autocomplete = "";
              safe_search = 0;
              default_lang = "all";
            };
            engines = [
              {
                name = "brave";
                disabled = true;
              }
              {
                name = "brave.news";
                disabled = true;
              }
            ];
            plugins = {
              "searx.plugins.calculator.SXNGPlugin".active = true;
              "searx.plugins.infinite_scroll.SXNGPlugin".active = true;
              "searx.plugins.unit_converter.SXNGPlugin".active = true;
              # "searx.plugins.time_zone.SXNGPlugin".active = true;
              "searx.plugins.tracker_url_remover.SXNGPlugin".active = true;
              "searx.plugins.hostnames.SXNGPlugin".active = true;
            };
            hostnames.replace = {
              "(.*\\.)?youtube\\.com$" = "invidiousruiz.duckdns.org";
              "(.*\\.)?youtu\\.be$" = "invidiousruiz.duckdns.org";
            };
          };
        };
        networking.firewall.allowedTCPPorts = [5050];
        system.stateVersion = "26.11";
      };
    };
  };
}
