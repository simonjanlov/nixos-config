{ config, lib, pkgs, ...}:

let
  cfg = config.simon.common-graphical;
in
with lib;

{
  options.simon.common-graphical =
    {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether to enable common graphical environment configuration.
        '';
      };
    };

  config = mkIf cfg.enable
    {
      environment.systemPackages = with pkgs;
        [
          gparted
          firefox
          slack
          bitwarden-desktop
          spotify
          gimp
          element-desktop
        ];

      services.gnome.gnome-keyring.enable = true;

      # Configure keymap in X11
      services.xserver.xkb.layout = "se";
      services.xserver.xkb.options = "eurosign:e,ctrl:nocaps";

      services.hardware.bolt.enable = true;

      services.displayManager.gdm.enable = true;

      fonts.packages = with pkgs; [
        iosevka
        nerd-fonts.departure-mono
        nerd-fonts.dejavu-sans-mono
      ];

      services.fwupd.enable = true;

      home-manager.users.simon = { lib, ... }:
        {
          programs.foot = {
            enable = true;
            settings = {
              main = {
                font = "monospace:size=9";
              };
              colors-dark = {
                # alpha = 0.97;

                # ef-dream based theme
                background = "222025";
                foreground = "d9ccbb";
                regular0 = "23222a";
                regular1 = "e06c9f";
                regular2 = "59a894";
                regular3 = "d19a66";
                regular4 = "6fa4d8";
                regular5 = "f0a6c4";
                regular6 = "5e7fa6";
                regular7 = "d0c7bb";
                bright0 = "4d4d5d";
                bright1 = "ff8ab5";
                bright2 = "7fd1bd";
                bright3 = "e6c89a";
                bright4 = "8fc1ff";
                bright5 = "ffb3d1";
                bright6 = "7aa7c7";
                bright7 = "ffffff";
                selection-background = "52355f";
                selection-foreground = "d9ccbb";
              };
              csd = {
                size = 0;
              };
              scrollback = {
                lines = 20000;
              };
            };
          };
        };
    };
}
