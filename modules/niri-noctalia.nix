{ config, lib, pkgs, ... }:
let
  cfg = config.simon.niri;
in
with lib;
{
  options.simon.niri =
    {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = ''
        Whether to enable a Niri / Noctalia desktop environment.
      '';
      };
    };

  config = mkIf cfg.enable
    {
      simon.common-graphical.enable = true;

      programs.niri.enable = true;

      environment.systemPackages = with pkgs;
        [
          xwayland-satellite
        ];

      home-manager.users.simon = { lib, ... }:
        {
          services.network-manager-applet.enable = true;
          services.polkit-gnome.enable = true;
          services.udiskie.enable = true;
          systemd.user.services.udiskie.Service.Environment = [
            "DE=gnome" # Always be gnome to xdg-open
          ];

          wayland.windowManager.niri = {
            enable = true;
            systemd.enable = false;
            settings =
              let
                noctalia = argList: { spawn = [ "noctalia" "msg" ] ++ argList; };
                noctalia-locked = argList: { _props.allow-when-locked = true; spawn = [ "noctalia" "msg" ] ++ argList; };
              in
                mkMerge [
                  {
                    ### GENERAL ###
                    prefer-no-csd = {};
                    hotkey-overlay.skip-at-startup = {};
                    screenshot-path = "~/Screenshots/%Y-%m-%d %H-%M-%S.png";

                    cursor = {
                      xcursor-theme = "breeze_cursors";
                      xcursor-size = 48;
                      hide-when-typing = {};
                      hide-after-inactive-ms = 1000;
                    };

                    ### INPUTS ###
                    input = {
                      warp-mouse-to-focus = {};
                      focus-follows-mouse._props = { max-scroll-amount = "10%"; };
                      workspace-auto-back-and-forth = {};

                      keyboard.xkb = {
                        layout = "se";
                        options = "eurosign:e,ctrl:nocaps";
                      };
                      trackpoint = {
                        accel-profile = "flat";
                        accel-speed = 0.0;
                      };
                    };

                    ### KEYBINDINGS ###
                    binds = {
                      "Mod+Space" = noctalia ["panel-toggle" "launcher"];
                      "Mod+L" = noctalia ["session" "lock"];
                      "Mod+Escape" = noctalia ["panel-toggle" "session"];
                      "Mod+Tab".toggle-overview = {};
                      "Mod+Minus".toggle-column-tabbed-display = {};
                      "Mod+Q" = {
                        _props.repeat = false;
                        close-window = {};
                      };
                      "Mod+BackSpace" = {
                        _props.repeat = false;
                        close-window = {};
                      };
                      "Mod+Shift+E".quit = {};
                      # "Mod+Ctrl+Shift+E" = {
                      #   quit._props = { skip-confirmation = true; };
                      # };
                      Print.screenshot = {};
                      "Ctrl+Print".screenshot-screen = {};

                      ## XF86 Keys ##
                      XF86AudioRaiseVolume = noctalia-locked ["volume-up"];
                      XF86AudioLowerVolume = noctalia-locked ["volume-down"];
                      XF86AudioMute = noctalia-locked ["volume-mute"];
                      XF86AudioMicMute = noctalia-locked ["mic-mute"];
                      XF86MonBrightnessUp = noctalia-locked ["brightness-up"];
                      XF86MonBrightnessDown = noctalia-locked ["brightness-down"];

                      "Mod+Alt+N" = noctalia-locked ["nightlight-toggle"];

                      ## Focus other window ##
                      "Mod+Left".focus-column-left-or-last = {};
                      "Mod+Down".focus-window-down-or-top = {};
                      "Mod+Up".focus-window-up-or-bottom = {};
                      "Mod+Right".focus-column-right-or-first = {};

                      ## Focus other monitor ##
                      "Mod+Shift+Left".focus-monitor-left =  {};
                      "Mod+Shift+Right".focus-monitor-right =  {};
                      "Mod+Shift+Up".focus-monitor-up =  {};
                      "Mod+Shift+Down".focus-monitor-down =  {};

                      ## Move workspace to other monitor ##
                      "Shift+Ctrl+Alt+Left".move-workspace-to-monitor-left = {};
                      "Shift+Ctrl+Alt+Right".move-workspace-to-monitor-right = {};
                      "Shift+Ctrl+Alt+Up".move-workspace-to-monitor-up = {};
                      "Shift+Ctrl+Alt+Down".move-workspace-to-monitor-down = {};

                      ## Move window ##
                      "Mod+Ctrl+Left".move-column-left = {};
                      "Mod+Ctrl+Down".move-window-down = {};
                      "Mod+Ctrl+Up".move-window-up = {};
                      "Mod+Ctrl+Right".move-column-right = {};
                      "Mod+Ctrl+H".move-column-left = {};
                      "Mod+Ctrl+J".move-window-down = {};
                      "Mod+Ctrl+K".move-window-up = {};
                      "Mod+Ctrl+L".move-column-right = {};

                      ## Consume/expel ##
                      "Mod+Ctrl+Comma".consume-or-expel-window-left = {};
                      "Mod+Ctrl+Period".consume-or-expel-window-right = {};
                      "Mod+Ctrl+Minus".consume-window-into-column = {};

                      ## Column width ##
                      "Mod+Comma".set-column-width = "-10%";
                      "Mod+Period".set-column-width = "+10%";
                      "Mod+R".switch-preset-column-width = {};
                      "Mod+Shift+R".switch-preset-column-width-back = {};
                      "Mod+Ctrl+Shift+R".switch-preset-window-height = {};
                      "Mod+Ctrl+R".reset-window-height = {};
                      "Mod+F".maximize-column = {};
                      "Mod+Shift+F".fullscreen-window = {};

                      ## Focus workspace ##
                      "Mod+Page_Down".focus-workspace-down = {};
                      "Mod+Page_Up".focus-workspace-up = {};
                      "Mod+1".focus-workspace = "01-dashboard";
                      "Mod+2".focus-workspace = "02-emacs";
                      "Mod+3".focus-workspace = "03-terminal";
                      "Mod+4".focus-workspace = "04-browser";
                      "Mod+5".focus-workspace = "05-chat";
                      "Mod+6".focus-workspace = "06-misc";

                      ## Move window to workspace ##
                      "Mod+Shift+1".move-window-to-workspace = "01-dashboard";
                      "Mod+Shift+2".move-window-to-workspace = "02-emacs";
                      "Mod+Shift+3".move-window-to-workspace = "03-terminal";
                      "Mod+Shift+4".move-window-to-workspace = "04-browser";
                      "Mod+Shift+5".move-window-to-workspace = "05-chat";
                      "Mod+Shift+6".move-window-to-workspace = "06-misc";

                      ## Spawn programs ##
                      "Mod+E".spawn = [ "emacs" ];
                      "Mod+T".spawn = [ "foot" ];
                    };

                    ### VISUAL LAYOUT ###
                    layout = {
                      shadow.draw-behind-window = true;
                      center-focused-column = "never";
                      always-center-single-column = {};
                      preset-column-widths._children = [
                        { proportion = 0.33333; }
                        { proportion = 0.5; }
                        { proportion = 0.66667; }
                      ];
                      focus-ring = {
                        off = {};
                        # width = 3;
                        # # active-color = "blue";
                        # # active-gradient._props = {
                        # #   from = "black";
                        # #   to = "white";
                        # #   angle = 45;
                        # # };
                      };
                      border = {
                        width = 3;
                        # active-color = "#b3dcff"; # blueish
                        # active-color = "#8f80ff"; # violet
                        # active-color = "#dfb8f5"; # magenta
                        active-color = "fdee9c"; # yellow
                        inactive-color = "#f7f1ff";
                      };
                      background-color = "#333333";
                      default-column-display = "normal";
                      tab-indicator = {
                        on = {};
                        position = "bottom";
                        corner-radius = 2;
                        hide-when-single-tab = {};
                        length._props = { total-proportion = 0.9; };
                        width = 5;
                        active-gradient._props = {
                          angle = 90;
                          from = "rgb(242, 205, 205)";
                          to = "rgb(245, 194, 231)";
                          relative-to = "workspace-view";
                        };
                        inactive-gradient._props = {
                          angle = 315;
                          from = "rgb(116, 199, 236)";
                          to = "rgb(203, 166, 247)";
                          relative-to = "workspace-view";
                        };
                        gap = 8;
                        gaps-between-tabs = 10;
                      };
                      gaps = 10;
                      struts = {
                        left = 30;
                        right = 30;
                        top = 10;
                        bottom = 10;
                      };
                    };

                    _children = [
                      { spawn-at-startup = "firefox"; }
                      { spawn-at-startup = "foot"; }
                      { spawn-at-startup = "foot"; }
                      { spawn-at-startup = "emacs"; }

                      {
                        ## GENERAL WINDOW RULES ##
                        window-rule = {
                          geometry-corner-radius = 6.0;
                          clip-to-geometry = true;
                          draw-border-with-background = false;
                          # opacity = 0.95; # System-wide setting
                        };
                      }
                      {
                        ## Inactive window transparency
                        window-rule._children = [
                          {
                            match._props = {
                              is-active = false;
                            };
                            background-effect.blur = true;
                          }
                          { opacity = 0.65; }
                        ];
                      }
                      {
                        window-rule._children = [
                          {
                            match._props = {
                              app-id = "dev.noctalia.Noctalia";
                            };
                          }
                          { opacity = 0.95; }
                        ];
                      }
                      {
                        window-rule._children = [
                          {
                            match._props = {
                              app-id = "slack";
                            };
                          }
                          { open-maximized = true; }
                        ];
                      }
                      {
                        window-rule._children = [
                          {
                            match._props = {
                              app-id = "firefox";
                              at-startup = true;
                            };
                          }
                          # { opacity = 0.95; }
                          { open-on-workspace = "04-browser"; }
                        ];
                      }
                      {
                        window-rule._children = [
                          {
                            match._props = {
                              app-id = "foot";
                              at-startup = true;
                            };
                          }
                          { open-on-workspace = "03-terminal"; }
                        ];
                      }
                      # {
                      #   window-rule._children = [
                      #     {
                      #       match._props = {
                      #         app-id = "foot";
                      #       };
                      #       background-effect.blur = true;
                      #       # background-effect.noise = 0.15;
                      #     }
                      #     { opacity = 0.97; }
                      #   ];
                      # }
                      {
                        # Emacs at startup should open on 02-emacs
                        window-rule._children = [
                          {
                            match._props = {
                              app-id = "Emacs";
                              at-startup = true;
                            };
                          }
                          { open-on-workspace = "02-emacs"; }
                        ];
                      }
                      {
                        # Any Emacs opens maximized
                        window-rule._children = [
                          {
                            match._props = {
                              app-id = "Emacs";
                            };
                          }
                          { open-maximized = true; }
                        ];
                      }

                      ## WORKSPACES ##
                      { workspace._args = [ "01-dashboard" ]; }
                      { workspace._args = [ "02-emacs" ]; }
                      { workspace._args = [ "03-terminal" ]; }
                      { workspace._args = [ "04-browser" ]; }
                      { workspace._args = [ "05-chat" ]; }
                      { workspace._args = [ "06-misc" ]; }

                      # { workspace = {
                      #     _args = [ "02-emacs" ];
                      #     open-on-output = "Dell Inc. DELL U3223QE 557Y9P3";
                      #   };
                      # }
                    ];
                  }

                  (mkIf config.simon.work.enable
                    {
                      _children = [
                        { spawn-sh-at-startup = "emacs ~/Documents/notes/general-daily/notes-log-2026.org"; }
                        { spawn-at-startup = "slack"; }
                        {
                          window-rule._children = [
                            {
                              match._props = {
                                app-id = "slack";
                                at-startup = true;
                              };
                            }
                            { open-on-workspace = "05-chat"; }
                          ];
                        }
                      ];
                    }
                  )

                  (mkIf (config.networking.hostName == "michi")
                    {
                      input.touchpad.tap = {};
                    })

                  (mkIf (config.networking.hostName == "aibo")
                    {
                      _children = [
                        ## OUTPUTS FOR AIBO ##
                        {
                          output = {
                            _args = [ "eDP-1" ];
                            scale = 2.0;
                            position._props = {
                              x = 0;
                              y = 0;
                            };
                          };
                        }
                        {
                          output = {
                            _args = [ "Dell Inc. DELL U3223QE 557Y9P3" ];
                            scale = 1.25;
                            position._props = {
                              x = -576;
                              y = -1728;
                            };
                          };
                        }
                      ];
                    })
                ];
          };
          programs.noctalia = {
            enable = true;
            systemd.enable = true;
            settings = /etc/nixos/modules/dotfiles/noctalia/noctalia-config.toml;
            customPalettes = {
              "2026-12-04-08-23-20-rb" = /etc/nixos/modules/dotfiles/noctalia/2026-12-04-08-23-20-rb.json; };
          };
        };
    };
}
