{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.invidious = {
    pkgs,
    config,
    ...
  }: {
    #NOTE: idk if neccesary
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

    containers.invidiouss = {
      forwardPorts = [
        {
          protocol = "tcp";
          hostPort = 3000;
          containerPort = 3000;
        }
      ];
      autoStart = true;
      privateNetwork = true;
      restartIfChanged = true;
      hostAddress = "10.100.0.1";
      localAddress = "10.100.0.2";
      extraFlags = [
        "--system-call-filter=bpf"
      ];

      config = {
        services.invidious = {
          enable = true;
          port = 3000;
          domain = "invidiousruiz.duckdns.org";
          database.createLocally = true;
          settings = {
            #   # https_only = true;
            external_port = 443;
            db = {
              dbname = "invidious";
              user = "invidious";
            };
            default_user_preferences = {
              "quality" = "dash";
              "quality_dash" = "1080p";
              "locale" = "es";
            };
            check_tables = true;
            invidious_companion = [
              {
                private_url = "http://10.100.0.2:8282/companion";
              }
            ];
            #   #NOTE: seria mejor hacerlo sops dependiente
            invidious_companion_key = "pee5Iupahneithij";
            hmac_key = "eec2Eeth2ReiBuukiew2";
          };
          # hmacKeyFile = config.sops.secrets."invidious/hmac_key".path or null;
          # extraSettingsFile = config.sops.templates."invidious-extra.json".path or null;
        };
        # PostgreSQL is managed declaratively by NixOS.
        services.postgresql = {
          enable = true;
        };
        virtualisation.oci-containers.backend = "docker";

        virtualisation.oci-containers.containers.invidious-companion = {
          image = "quay.io/invidious/invidious-companion:latest";
          imageFile =
            pkgs.dockerTools.pullImage
            {
              imageName = "quay.io/invidious/invidious-companion";
              imageDigest = "sha256:1af9181595a226338ee3133cce04b34af4fd6491de12928496ec4df3067a181a";
              hash = "sha256-/A5ByE9XmDfOpwMxumNZ7Ry0jd9zjV5+DqlH8yx7e0M=";
              finalImageName = "quay.io/invidious/invidious-companion";
              finalImageTag = "latest";
            };

          environment = {
            #NOTE: seria mejor hacerlo sops dependiente
            SERVER_SECRET_KEY = "pee5Iupahneithij";
            HOST = "10.100.0.2";
            PORT = "8282";
          };
          #NOTE: sigue sin darme buena espina
          environmentFiles = [
            # (config.sops.templates."invidious-companion.env".path or null)
          ];

          extraOptions = [
            "--network=host"
            "--cap-drop=ALL"
            "--read-only"
            "--security-opt=no-new-privileges:true"
          ];

          volumes = [
            "companioncache:/var/tmp/youtubei.js:rw"
          ];
        };

        networking.firewall.allowedTCPPorts = [3000];

        # #NOTE: ES MUY IMPORTANTE MANTENER ACTUALIZADO INVIDIOUS POR MEDIO DE FLAKES UPDATE
        # #http://127.0.0.1:3000
        # services.invidious = {
        #   enable = true;
        #   package = pkgs.invidious;
        #   # Same externally visible port as your Docker setup.
        #   port = 3000;
        #
        #   # address = "0.0.0.0";
        #   # Listen only locally if nginx/Caddy will proxy it.
        #   # Use "0.0.0.0" if you want port 3000 directly accessible.
        #   # address = "127.0.0.1";
        #   # domain = "invidiousruiz.duckdns.org";
        #   database.createLocally = true;
        #   settings = {
        #     # https_only = true;
        #     external_port = 443;
        #     db = {
        #       dbname = "invidious";
        #       user = "invidious";
        #     };
        #     default_user_preferences = {
        #       "quality" = "dash";
        #       "quality_dash" = "1080p";
        #       "locale" = "es";
        #     };
        #     check_tables = true;
        #     invidious_companion = [
        #       {
        #         private_url = "http://10.100.0.2:8282/companion";
        #       }
        #     ];
        #     #NOTE: seria mejor hacerlo sops dependiente
        #     # invidious_companion_key = "pee5Iupahneithij";
        #     # hmac_key = "eec2Eeth2ReiBuukiew2";
        #   };
        #   #NOTE: no me gusta como queda este la verdad
        #   hmacKeyFile = config.sops.secrets."invidious/hmac_key".path or null;
        #   extraSettingsFile =
        #     config.sops.templates."invidious-extra.json".path or null;
        # };
        #
        # # PostgreSQL is managed declaratively by NixOS.
        # services.postgresql = {
        #   enable = true;
        # };
        # virtualisation.oci-containers.backend = "docker";
        #
        # virtualisation.oci-containers.containers.invidious-companion = {
        #   image = "quay.io/invidious/invidious-companion:latest";
        #   imageFile =
        #     pkgs.dockerTools.pullImage
        #     {
        #       imageName = "quay.io/invidious/invidious-companion";
        #       imageDigest = "sha256:1af9181595a226338ee3133cce04b34af4fd6491de12928496ec4df3067a181a";
        #       hash = "sha256-/A5ByE9XmDfOpwMxumNZ7Ry0jd9zjV5+DqlH8yx7e0M=";
        #       finalImageName = "quay.io/invidious/invidious-companion";
        #       finalImageTag = "latest";
        #     };
        #
        #   environment = {
        #     #NOTE: seria mejor hacerlo sops dependiente
        #     # SERVER_SECRET_KEY = "pee5Iupahneithij";
        #     HOST = "10.100.0.2";
        #     PORT = "8282";
        #   };
        #   #NOTE: sigue sin darme buena espina
        #   environmentFiles = [
        #     (config.sops.templates."invidious-companion.env".path or null)
        #   ];
        #
        #   extraOptions = [
        #     "--network=host"
        #     "--cap-drop=ALL"
        #     "--read-only"
        #     "--security-opt=no-new-privileges:true"
        #   ];
        #
        #   volumes = [
        #     "companioncache:/var/tmp/youtubei.js:rw"
        #   ];
        # };
        system.stateVersion = "26.05"; # Did you read the comment?
      };
    };

    #NOTE: ES MUY IMPORTANTE MANTENER ACTUALIZADO INVIDIOUS POR MEDIO DE FLAKES UPDATE
    #http://127.0.0.1:3000
    # services.invidious = {
    #   enable = true;
    #   package = pkgs.invidious;
    #   # Same externally visible port as your Docker setup.
    #   port = 3000;
    #   # Listen only locally if nginx/Caddy will proxy it.
    #   # Use "0.0.0.0" if you want port 3000 directly accessible.
    #   address = "127.0.0.1";
    #   domain = "invidiousruiz.duckdns.org";
    #   database.createLocally = true;
    #   settings = {
    #     # https_only = true;
    #     external_port = 443;
    #     db = {
    #       dbname = "invidious";
    #       user = "invidious";
    #     };
    #     default_user_preferences = {
    #       "quality" = "dash";
    #       "quality_dash" = "1080p";
    #       "locale" = "es";
    #     };
    #     check_tables = true;
    #     invidious_companion = [
    #       {
    #         private_url = "http://127.0.0.1:8282/companion";
    #       }
    #     ];
    #     #TODO: seria mejor hacerlo sops dependiente
    #     invidious_companion_key = "pee5Iupahneithij";
    #     hmac_key = "eec2Eeth2ReiBuukiew2";
    #   };
    # };

    # PostgreSQL is managed declaratively by NixOS.
    # services.postgresql = {
    #   enable = true;
    # };
    # virtualisation.oci-containers.backend = "docker";
    #
    # virtualisation.oci-containers.containers.invidious-companion = {
    #   image = "quay.io/invidious/invidious-companion:latest";
    #   pull = "always";
    #   # imageFile = {};
    #
    #   environment = {
    #     #TODO: seria mejor hacerlo sops dependiente
    #     SERVER_SECRET_KEY = "pee5Iupahneithij";
    #     HOST = "127.0.0.1";
    #     PORT = "8282";
    #   };
    #
    #   extraOptions = [
    #     "--network=host"
    #     "--cap-drop=ALL"
    #     "--read-only"
    #     "--security-opt=no-new-privileges:true"
    #   ];
    #
    #   volumes = [
    #     "companioncache:/var/tmp/youtubei.js:rw"
    #   ];
    # };
  };
}
