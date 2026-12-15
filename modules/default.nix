{ ... }:

{
  imports =
    [
      ./backups.nix
      ./cachix.nix
      ./common.nix
      ./gnome.nix
      ./gnome-paperwm.nix
      ./emacs.nix
      ./nginx-base.nix
      ./netdata.nix
      ./intrusion-prevention.nix
      ./deployment-tools.nix
      ./work.nix
      ./immich.nix
      ./domain.nix
      ./vaultwarden.nix
      ./home-assistant.nix
      ./mealie.nix
      ./local-llm.nix
      ./nextcloud.nix
      ./collabora.nix
      ./prompt-styling.nix
      ./msmtp.nix
      ./tube-archivist.nix
      ./karakeep.nix
      ./common-graphical.nix
      ./niri-noctalia.nix
    ];
}
