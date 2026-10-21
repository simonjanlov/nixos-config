{ config, pkgs, lib, ... }:

let
  cfg = config.simon.tube-archivist;
  keys = config.deployment.keys;
  tubearchivistRedisConfig = config.services.redis.servers.tubearchivist;
in

{
  options.simon.tube-archivist =
    {
      enable = lib.mkOption {
        default = false;
        example = true;
        description = ''
        Whether to host Tube Archivist.
      '';
      };

      mediaLocation = lib.mkOption {
        default = "/srv/media/tubearchivist";
        example = "/var/lib/tubearchivist";
        description = ''
        Where to store the Youtube video files.
      '';
      };

    };

  config = lib.mkIf cfg.enable
    {
      users = {
        users.tubearchivist = {
          isSystemUser = true;
          uid = 975;
          group = "tubearchivist";
          home = "/var/lib/tubearchivist";
          createHome = true;
          linger = true;
          extraGroups = [ "keys" ];
          subUidRanges = [ { startUid = 100000; count = 65536; } ];
          subGidRanges = [ { startGid = 100000; count = 65536; } ];
        };
        groups.tubearchivist = {
          gid = 978;
        };
      };

      virtualisation.podman.defaultNetwork.settings.dns_enabled = true;
      virtualisation.oci-containers.containers.tubearchivist = {
        podman.user = "tubearchivist";
        image = "bbilly1/tubearchivist:v0.5.12";
        environment = {
          ES_URL = "http://127.0.0.1:9200";
          REDIS_CON = "redis://${tubearchivistRedisConfig.bind}:${builtins.toString tubearchivistRedisConfig.port}";
          TA_USERNAME = "admin";
          TA_BACKEND_PORT = "8081";
          TA_HOST = "https://tube.${config.simon.domain.homelab.domain}";
          TZ = config.time.timeZone;
        };
        environmentFiles = [ "${keys.tubearchivist-secrets.path}" ];
        volumes = [
          "${cfg.mediaLocation}:/youtube"
          "tubearchivist-data:/cache"
        ];
        extraOptions = [ "--network=host" ];
      };

      simon.backups.paths = [
        cfg.mediaLocation # Youtube videos
        config.users.users.tubearchivist.home # Container and state
      ];
      virtualisation.oci-containers.containers.tubearchivist-es = {
        image = "bbilly1/tubearchivist-es";
        environment = {
          ES_JAVA_OPTS = "-Xms1g -Xmx1g";
          "xpack.security.enabled" = "true";
          "discovery.type" = "single-node";
          "path.repo" = "/usr/share/elasticsearch/data/snapshot";
        };
        environmentFiles = [ "${keys.tubearchivist-secrets.path}" ];
        volumes = [ "tubearchivist-es:/usr/share/elasticsearch/data" ];
        ports = [ "9200:9200" ];
      };

      services.redis.servers.tubearchivist.enable = true;
      services.redis.servers.tubearchivist.port = 6379;

      services.nginx.virtualHosts =
        {
          "tube.${config.simon.domain.homelab.domain}" =
            {
              forceSSL = true;
              enableACME = true;

              extraConfig = ''
                proxy_buffering off;
                '';

              locations."/" = {
                proxyPass = "http://127.0.0.1:8000";
                proxyWebsockets = true;
              };
            };
        };
    };
}
