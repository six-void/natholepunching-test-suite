{ config, lib, pkgs, lanPort, backbonePort, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_5_15;

  virtualisation.vmVariant.virtualisation = {
    memorySize = 1024;
    cores = 2;
    graphics = false;
    qemu.networkingOptions = lib.mkForce [
      # WAN to backbone
      "-netdev socket,id=wan,connect=127.0.0.1:${toString backbonePort}"
      "-device virtio-net-pci,netdev=wan"

      # LAN to client
      "-netdev socket,id=lan,listen=:${toString lanPort}"
      "-device virtio-net-pci,netdev=lan"
    ];
  };

  networking = {
    useDHCP = false;
    interfaces = {
      eth0.ipv4.addresses = [{
        address = "10.0.${if lanPort == 6001 then "1" else "2"}.2";
        prefixLength = 24;
      }];

      eth1.ipv4.addresses = [{
        address = "192.168.100.1";
        prefixLength = 24;
      }];
    };

    nat = {
      enable = true;
      externalInterface = "eth0";
      internalInterfaces = [ "eth1" ];
    };
  };

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

  services.dnsmasq = {
    enable = true;
    settings = {
      interface = "eth1";
      dhcp-range = "192.168.100.100,192.168.100.200,12h";
    };
  };

  system.stateVersion = "23.05";
}
