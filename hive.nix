### Configuration for deployment with colmena ###
{
  meta = {
    nixpkgs = ./modules/nixpkgs-stable;

    nodeNixpkgs = {
      aibo = ./modules/nixpkgs-unstable;
      michi = ./modules/nixpkgs-unstable;
    };
  };

  # Attribute name must match the networking.hostName
  aibo = { ... }: {

    deployment = {
      allowLocalDeployment = true;
      targetHost = null;
      keys."rclone.conf".destDir = "/etc/keys";
      keys."restic-password".destDir = "/etc/keys";
    };

    imports = [ ./machines/aibo.nix ];
  };

  michi = { ... }: {

    deployment = {
      allowLocalDeployment = true;
      targetHost = null;
    };

    imports = [ ./machines/michi.nix ];
  };

  kumo = { ... }: {

    deployment = {
      targetHost = "dyn.iikon.se";
      keys = {
        "cloudflare-DNS-token".keyFile = "/etc/nixos/secrets/cloudflare-DNS-token";
        "htpasswd-netdata-kumo".keyFile = "/etc/nixos/secrets/htpasswd-netdata-kumo";
        "htpasswd-netdata-kumo".user = "nginx";
        "vaultwarden-env".keyFile = "/etc/nixos/secrets/vaultwarden.env";
        "vaultwarden-env".user = "vaultwarden";
        "mealie-secrets".keyFile = "/etc/nixos/secrets/mealie-secrets-kumo";
        "nextcloud-admin-pw".keyFile = "/etc/nixos/secrets/nextcloud-admin-pw";
        "nextcloud-secrets".keyFile = "/etc/nixos/secrets/nextcloud-secrets-kumo";
        "msmtp-secrets".keyFile = "/etc/nixos/secrets/msmtp-secrets-kumo";
        "tubearchivist-secrets".keyFile = "/etc/nixos/secrets/tubearchivist-secrets-kumo";
        "tubearchivist-secrets".user = "tubearchivist";
      };
    };

    imports = [ ./machines/kumo.nix ];
  };
}
