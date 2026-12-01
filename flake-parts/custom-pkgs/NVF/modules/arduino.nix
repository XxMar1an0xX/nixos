{
  self,
  inputs,
  ...
}: {
  flake.modules.nvf.arduino = {
    pkgs,
    lib,
    ...
  }: {
    config.vim = {
      #NOTE: dependencias
      extraPackages = with pkgs; [
        arduino-language-server
        libclang
        self.packages.${pkgs.stdenv.hostPlatform.system}.arduinoPatched
      ];

      extraPlugins = {
        Arduino-Nvim = {
          package = pkgs.vimUtils.buildVimPlugin {
            name = "Arduino-Nvim";
            src = inputs.arduino-nvim;
          };
          setup =
            /*
            lua
            */
            ''
              vim.api.nvim_create_autocmd("FileType", {
                      pattern = "arduino",
                      callback = function()
                              require("Arduino-Nvim").setup({
                                      -- clangd = "${pkgs.libclang}/bin/clangd",
                                      -- root_dir = ""
                                      baudrate = 115200,
                                      board = "esp32:esp32:esp32",
                              })
                      end,
              })
            '';
        };
      };
    };
  };
}
