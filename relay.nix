# Relay VM: acts as the WAN-side backbone.
# Listens on backbonePort; routers connect here as their upstream.
{ lib, pkgs, backbonePort, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_5_15;

  virtualisation.vmVariant.virtualisation = {
    memorySize = 512;
    cores      = 1;
    graphics   = false;
    qemu.networkingOptions = lib.mkForce [
      "-netdev socket,id=wan,listen=:${toString backbonePort}"
      "-device virtio-net-pci,netdev=wan"
    ];
  };

  networking = {
    useDHCP = false;
    interfaces.eth0.ipv4.addresses = [{
      address      = "10.0.0.1";
      prefixLength = 24;
    }];
  };

  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [ rustup curl ];

  system.stateVersion = "23.05";
}
