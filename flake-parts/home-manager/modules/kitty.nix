{
  self,
  inputs,
  ...
}: {
  flake.homeModules.kitty = {lib, ...}: {
    programs.kitty = {
      enable = true;
      extraConfig = ''
        include themes/noctalia.conf
      '';
      settings = lib.mkForce {
        cursor_trail = 1;
        confirm_os_window_close = 0;
        enable_audio_bell = false;
        cursor_stop_blinking_after = 0;
        bell_on_tab = true;
        background_opacity = 0.85;
        allow_remote_control = true;
        dynamic_background_opacity = true;
        shell_integration = true;

        # custom_shaders = "inside-the-matrix";
      };
      keybindings = {
        "ctrl+c" = "copy_or_interrupt";
        "ctrl+v" = "paste_from_clipboard";
        "ctrl+y" = "copy_last_command_output";
      };
    };
  };
}
