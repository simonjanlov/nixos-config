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

      services.udisks2.enable = true;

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

              #   # ef-dream based theme
              #   background = "222025";
              #   foreground = "d9ccbb";
              #   regular0 = "23222a";
              #   regular1 = "e06c9f";
              #   regular2 = "59a894";
              #   regular3 = "d19a66";
              #   regular4 = "6fa4d8";
              #   regular5 = "f0a6c4";
              #   regular6 = "5e7fa6";
              #   regular7 = "d0c7bb";
              #   bright0 = "4d4d5d";
              #   bright1 = "ff8ab5";
              #   bright2 = "7fd1bd";
              #   bright3 = "e6c89a";
              #   bright4 = "8fc1ff";
              #   bright5 = "ffb3d1";
              #   bright6 = "7aa7c7";
              #   bright7 = "ffffff";
              #   selection-background = "52355f";
              #   selection-foreground = "d9ccbb";

                # doom-monokai-spectrum based theme
                foreground = "f7f1ff";  # fg
                background = "222222";  # bg
                regular0 = "363537";    # black   (base3)
                regular1 = "fc618d";    # red
                regular2 = "7bd88f";    # green
                regular3 = "fce566";    # yellow
                regular4 = "5ad4e6";    # blue
                regular5 = "948ae3";    # magenta -> violet
                regular6 = "fd9353";    # cyan  -> orange
                regular7 = "b6b2bc";    # white   (base8)
                bright0 = "69676c";     # bright black (base6)
                bright1 = "fc618d";
                bright2 = "7bd88f";
                bright3 = "fce566";
                bright4 = "fd9353";
                bright5 = "948ae3";
                bright6 = "5ad4e6";
                bright7 = "f7f1ff";     # bright white (fg)
                selection-foreground = "f7f1ff";
                selection-background = "525053";
                cursor = "222222 f7f1ff";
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
