{ config, lib, pkgs, routerLanPort, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_5_15;

  virtualisation.vmVariant.virtualisation = {
    memorySize = 512;
    cores = 1;
    graphics = false;
    qemu.networkingOptions = lib.mkForce [
      "-netdev socket,id=lan,connect=127.0.0.1:${toString routerLanPort}"
      "-device virtio-net-pci,netdev=lan"
    ];
  };

  networking.useDHCP = false;
  networking.interfaces.eth0.useDHCP = true;

  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [
    curl
    tcpdump
  ];

  system.stateVersion = "23.05";
}
