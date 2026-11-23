{ config, lib, pkgs, modulesPath, ... }:

{
  imports =
    [
      (modulesPath + "/installer/scan/not-detected.nix")
      ../modules
      ../modules/home-manager-stable/nixos
    ];

  simon.isStableSystem = true;

  simon.nextcloud.enable = true;
  simon.llm.openWebUI.enable = true;
  simon.mealie.enable = true;
  simon.immich.enable = true;
  simon.netdata.enable = true;
  simon.vaultwarden.enable = true;
  simon.home-assistant.enable = true;
  simon.intrusion-prevention.enable = true;
  simon.msmtp.enable = true;
  simon.tube-archivist.enable = true;
  simon.karakeep.enable = true;

  simon.backups.paths = [ "/srv/file-storage" ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };

  services.pulseaudio.enable = false;


  ### NETWORK SETUP ###

  networking.hostName = "kumo";
  networking.useDHCP = false;
  networking.nameservers = [ "192.168.1.1" ];

  systemd.network.enable = true;
  systemd.network.networks."wired" = {
    enable = true;
    matchConfig.Name = "enp8s0";
    DHCP = "no";
    address = [ "192.168.1.3/24" ];
    gateway = [ "192.168.1.1" ];
  };

  boot.initrd.systemd.network = config.systemd.network;

  services.resolved.enable = true;

  networking.networkmanager.enable = false;

  networking.firewall = {
    enable = true;
    allowPing = true;
    allowedTCPPorts = [ 80 443 ];
  };

  services.ddclient = {
    enable = true;
    protocol = "cloudflare";
    usev4 = "webv4, webv4=dynamicdns.park-your-domain.com/getip";
    usev6 = "no";
    zone = "iikon.se";
    domains = [ "dyn.iikon.se" ];
    username = "token";
    passwordFile = config.deployment.keys.cloudflare-DNS-token.path;
  };


  # SSH configuration.
  services.openssh = {
    enable = true;
    settings = {
     KbdInteractiveAuthentication = false;
     PasswordAuthentication = false;
     PermitRootLogin = "prohibit-password";
    };
  };

  # Disable systemd's power-saving targets.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  systemd.settings.Manager = { DefaultRestartSec = 3; };

  system.copySystemConfiguration = true;
  system.stateVersion = "24.11";


  ### HARDWARE CONFIGURATION ###

  boot.initrd.luks.devices.cryptroot.device = "/dev/disk/by-uuid/082e9a9b-bac9-434f-9795-c456dd1935c5";

  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "uas" "usbhid" "sd_mod" ];
  boot.initrd.kernelModules = [ "dm-snapshot" "r8169" ];

  boot.initrd.network = {
    enable = true;
    ssh.enable = true;
    ssh.hostKeys = [
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_rsa_key"
    ];
  };

  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" =
    { device = "/dev/root_vg/root";
      fsType = "btrfs";
      options = [
        "subvol=root"
        "x-systemd.device-timeout=infinity"
      ];
    };

  fileSystems."/boot" =
    { device = "/dev/disk/by-uuid/2818-18CF";
      fsType = "vfat";
      options = [ "fmask=0022" "dmask=0022" ];
    };

  fileSystems."/home" =
    { device = "/dev/root_vg/root";
      fsType = "btrfs";
      neededForBoot = true;
      options = [ "subvol=home" ];
    };

  fileSystems."/nix" =
    { device = "/dev/root_vg/root";
      fsType = "btrfs";
      options = [ "subvol=nix" ];
    };

  swapDevices = [ { device = "/dev/root_vg/swap"; } ];


  # APP-DATA RAID #

  boot.swraid.enable = true;
  boot.swraid.mdadmConf = ''
    MAILADDR simon.janlov@gmail.com
    MAILFROM simon.janlov@gmail.com
  '';

  fileSystems."/srv" = {
    device = "/dev/mapper/raid";
    fsType = "btrfs";
    options = [ "subvol=subvol_root" ];
    encrypted = {
      enable = true;
      blkDev = "/dev/disk/by-id/md-uuid-b610a794:6e81ba96:17d5401b:751b1691";
      keyFile = "/sysroot/etc/secrets/raid-keyfile";
      label = "raid";
    };
  };


  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.graphics.enable = true;
  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
  environment.sessionVariables = { LIBVA_DRIVER_NAME = "iHD"; };

  hardware.enableRedistributableFirmware = true;
}
