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
        };
        groups.tubearchivist = {
          gid = 978;
        };
      };

      virtualisation.podman.defaultNetwork.settings.dns_enabled = true;
      virtualisation.oci-containers.containers.tubearchivist = {
        # podman.user = "tubearchivist";
        image = "bbilly1/tubearchivist:v0.5.12";
        environment = {
          ES_URL = "http://127.0.0.1:9200";
          REDIS_CON = "redis://${tubearchivistRedisConfig.bind}:${builtins.toString tubearchivistRedisConfig.port}";
          HOST_UID = "${builtins.toString config.users.users.tubearchivist.uid}";
          HOST_GID = "${builtins.toString config.users.groups.tubearchivist.gid}";
          TA_USERNAME = "admin";
          TA_BACKEND_PORT = "8081";
          # TA_PASSWORD = "verysecret";
          # ELASTIC_PASSWORD = "verysecret";
          TA_HOST = "https://tube.dyn.iikon.se";
          TZ = config.time.timeZone;
        };
        environmentFiles = [ "${keys.tubearchivist-secrets.path}" ];
        volumes = [
          "/srv/media/tubearchivist:/youtube"
          "/var/cache/tubearchivist:/cache"
        ];
        extraOptions = [ "--network=host" ];
      };

      systemd.services.podman-tubearchivist = {
        serviceConfig = {
          RestartSec = 10;
        };
        unitConfig = {
          StartLimitInterval = 50;
          StartLimitBurst = 3;
        };
      };
      # # swap this for opensearch?
      # # try nix module for opensearch instead
      virtualisation.oci-containers.containers.tubearchivist-es = {
        image = "bbilly1/tubearchivist-es";
        environment = {
          # ELASTIC_PASSWORD = "verysecret";
          ES_JAVA_OPTS = "-Xms1g -Xmx1g";
          "xpack.security.enabled" = "true";
          "discovery.type" = "single-node";
          "path.repo" = "/usr/share/elasticsearch/data/snapshot";
        };
        environmentFiles = [ "${keys.tubearchivist-secrets.path}" ];
        volumes = [ "/var/lib/tubearchivist/elasticsearch:/usr/share/elasticsearch/data" ];
        ports = [ "9200:9200" ];
      };

      # services.elasticsearch.enable = true;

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
