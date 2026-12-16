{ config, lib, pkgs, ... }:

let
  cfg = config.simon.karakeep;
in
with lib;

{
  options.simon.karakeep =
    {
      enable = mkOption {
        type = types.bool;
        default = false;
        example = true;
        description = ''
          Whether to host the Karakeep server.
        '';
      };
      assetsDir = mkOption {
        type = types.str;
        default = "/srv/karakeep";
        description = ''
          The path where crawled assets will be stored.
        '';
      };
    };

  config = mkIf cfg.enable
    {
      services.karakeep = {
        enable = true;
        browser.exe = lib.getExe pkgs.ungoogled-chromium;
        extraEnvironment = {
          ASSETS_DIR = cfg.assetsDir;
          NEXTAUTH_URL = "https://karakeep.${config.simon.domain.homelab.domain}";
          DISABLE_SIGNUPS = "true";
          DISABLE_NEW_RELEASE_CHECK = "true";
          DB_WAL_MODE = "true";
          BROWSER_CONNECT_ONDEMAND = "true";
          CRAWLER_FULL_PAGE_ARCHIVE = "true";
        };
      };

      simon.nginx-base.enable = true;

      services.nginx.virtualHosts =
        {
          "karakeep.${config.simon.domain.homelab.domain}" =
            {
              forceSSL = true;
              enableACME = true;

              extraConfig = ''
                proxy_buffering off;
                '';

              locations."/" = {
                proxyPass = "http://127.0.0.1:3000";
                proxyWebsockets = true;
              };
            };
        };

      simon.backups.paths = [
        cfg.assetsDir
        "/var/lib/karakeep"
      ];

      # Headless chromium requires fonts/fontconfig
      fonts = {
        fontconfig.enable = true;
        enableDefaultPackages = true;
        packages = [ pkgs.noto-fonts ];
      };
    };
}
