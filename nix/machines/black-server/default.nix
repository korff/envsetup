{ config, pkgs, hostname, username, ... }:

{
  imports = [
    ../../modules/base.nix
    ../../modules/cli.nix
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # GPU compute only; no desktop session is enabled.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  networking.hostName = hostname;

  # Remote administration over SSH.
  services.openssh = {
    enable = true;
    openFirewall = true;
  };

  # Access to old Windows/external disks on demand over SSH.
  services.udisks2.enable = true;
  boot.supportedFilesystems = [ "ntfs3" "exfat" "vfat" "ext4" "btrfs" ];
  boot.kernelModules = [ "ntfs3" "exfat" ];

  environment.systemPackages = with pkgs; [
    dosfstools
    exfatprogs
    gptfdisk
    hdparm
    nvme-cli
    ntfs3g
    parted
    smartmontools
    udisks2
  ];

  users.users.${username} = {
    isNormalUser = true;
    description = "Martin Korff";
    extraGroups = [ "networkmanager" "wheel" "disk" ];
    shell = pkgs.fish;
  };

  system.stateVersion = "26.05";
}
