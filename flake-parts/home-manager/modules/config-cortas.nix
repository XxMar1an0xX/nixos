{
  self,
  inputs,
  ...
}: {
  flake.homeModules.config-cortas = {
    lib,
    pkgs,
    ...
  }: {
    home.packages = with pkgs; [poppler-utils];
    programs = {
      yazi = {
        enable = true;
        shellWrapperName = "y";
        theme = {
          indicator = {
            padding = {
              open = "";
              close = "";
            };
          };
        };
        plugins = {
          # mount = pkgs.yaziPlugins.mount;
          jump-to-char = pkgs.yaziPlugins.jump-to-char;
          # bookmarks = pkgs.yaziPlugins.bookmarks;
          # motions = pkgs.yaziPlugins.relative-motions;
          what-size = inputs.what-size;
          lsblk-mount = inputs.lsblk-mount;
          fs-usage = inputs.fs-usage;
          compress = inputs.compress;

          # duckdb = pkgs.yaziPlugins.duckdb;
          relative-motions = inputs.relative-motions;
          # office = inputs.office;

          # yazi-ssh = inputs.yazi-ssh;
        };
        settings = {
          mgr = {
            scrolloff = 4;
            linemode = "mtime";
            sort_by = "mtime";
            sort_reverse = true;
            sort_dir_first = true;
            show_hidden = true;
          };
          plugin = {
            prepend_previewers = [
              # # Office Documents
              # {
              #   mime = "application/openxmlformats-officedocument.*";
              #   run = "office";
              # }
              # {
              #   mime = "application/oasis.opendocument.*";
              #   run = "office";
              # }
              # {
              #   mime = "application/ms-*";
              #   run = "office";
              # }
              # {
              #   mime = "application/msword";
              #   run = "office";
              # }
              # {
              #   url = "*.docx";
              #   run = "office";
              # }
              # {
              #   url = "*.csv";
              #   run = "duckdb";
              # }
              # {
              #   url = "*.tsv";
              #   run = "duckdb";
              # }
              # {
              #   url = "*.json";
              #   run = "duckdb";
              # }
              # {
              #   url = "*.parquet";
              #   run = "duckdb";
              # }
              # {
              #   url = "*.xlsx";
              #   run = "duckdb";
              # }
              # {
              #   url = "*.duckdb";
              #   run = "duckdb";
              # }
            ];

            prepend_preloaders = [
              # # Office Documents
              # {
              #   mime = "application/openxmlformats-officedocument.*";
              #   run = "office";
              # }
              # {
              #   mime = "application/oasis.opendocument.*";
              #   run = "office";
              # }
              # {
              #   mime = "application/ms-*";
              #   run = "office";
              # }
              # {
              #   mime = "application/msword";
              #   run = "office";
              # }
              # {
              #   url = "*.docx";
              #   run = "office";
              # }
              # {
              #   url = "*.csv";
              #   run = "duckdb";
              #   multi = false;
              # }
              # {
              #   url = "*.tsv";
              #   run = "duckdb";
              #   multi = false;
              # }
              # {
              #   url = "*.xlsx";
              #   run = "duckdb";
              #   multi = false;
              # }
            ];
          };
        };
        keymap.mgr = {
          prepend_keymap = [
            {
              on = "!";
              for = "unix";
              run = ''shell "$SHELL" --block'';
              desc = "Open $SHELL here";
            }
            {
              on = ["c" "l"];
              run = ''shell --block -- localsend-controller send %s || { printf "Press Enter to return to Yazi "; read -r _; }'';
              desc = "Send with LocalSend Plus";
            }
            {
              on = ["M"];
              run = "plugin lsblk-mount";
              desc = "Mount manager";
            }
            {
              on = ["." "s"];
              run = "plugin what-size";
              desc = "Calculate size of selection or directory";
            }
            {
              on = ["F"];
              run = "plugin jump-to-char";
              desc = "jump to character";
            }
            {
              on = ["g" "r"];
              run = "cd /";
              desc = "go to root";
            }
            {
              on = ["C"];
              run = "plugin compress";
              desc = "Compress selected files";
            }
            {
              on = "H";
              run = "plugin duckdb -1";
              desc = "Scroll one column to the left";
            }
            {
              on = "L";
              run = "plugin duckdb +1";
              desc = "Scroll one column to the right";
            }
            {
              on = ["g" "o"];
              run = "plugin duckdb -open";
              desc = "open with duckdb";
            }
            {
              on = ["g" "u"];
              run = "plugin duckdb -ui";
              desc = "open with duckdb ui";
            }
            {
              on = ["u"];
              run = "plugin relative-motions";
              desc = "Trigger a new relative motion";
            }
          ];
        };
        initLua =
          /*
          lua
          */
          ''
            require("fs-usage"):setup({
                    position = {
                            parent = "Header",
                            align = "RIGHT",
                            order = 2000,
                    },
                    format = "both",
                    bar = true,
                    warning_threshold = -1,
            })
            require("relative-motions"):setup({
                    show_numbers = "relative_absolute",
                    show_motion = true,
            })
          '';
      };
      btop = {
        enable = true;
        settings = {
          color_theme = lib.mkForce "nord";
          update_ms = 500;
          graph_symbol = "braille";
          truecolor = true;
          theme_background = true;
          base_10_sizes = true;
          proc_sorting = "memory";
          # terminal_sync = false;
        };
      };
      keepassxc = {
        enable = true;
        # autostart = true;
        settings = {
          Browser = {
            Enabled = true;
            UpdateBinaryPath = false;
          };
          GUI = {
            ApplicationTheme = "dark";
            CompactMode = false;
            # HidePasswords = true;
            # MinimizeOnClose = true;
          };
          Security = {
            ClearClipboard = true;
            ClearClipboardTimeout = 15;
          };
        };
      };
      cava = {
        enable = true;
      };
      ripgrep = {
        enable = true;
      };

      fzf = {
        enable = true;
        enableBashIntegration = true;
      };
      starship = {
        enable = true;
        enableBashIntegration = true;
        # settings = lib.mkForce (builtins.fromTOML (builtins.readFile (pkgs.fetchFromGitHub {
        #     owner = "fredericrous";
        #     repo = "dotfiles";
        #     rev = "cf793fb3f87f8de1eb2e7c90a23252226d8aaf70";
        #     hash = "sha256-yr6HasmCorNsVRVeix3OM5Acqwk7K23HCvMMqyi0RT8=";
        #   }
        #   + "/private_dot_config/starship.toml")));
        # # + "/dotfiles/config/starship.toml")));
        settings = lib.mkForce (builtins.fromTOML (builtins.readFile ./../../../recursos/starship.toml));
      };

      bash = {
        enable = true;
        shellAliases = {
        };
      };
    };
    xdg.autostart.enable = true;
    services = {
      clipse = {
        # enable = true;
        # imageDisplay.type = "kitty";
      };
    };

    gtk = {
      enable = true;
      iconTheme = {
        name = "Papirus-Dark";
        # package = pkgs.papirus-icon-theme;
      };
    };
  };
}
