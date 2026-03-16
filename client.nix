# Client VM: simulates a device on a home LAN.
# Gets its IP, gateway, and DNS from the router via DHCP.
{ lib, pkgs, routerLanPort, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_5_15;

  virtualisation.vmVariant.virtualisation = {
    memorySize = 512;
    cores      = 1;
    graphics   = false;
    qemu.networkingOptions = lib.mkForce [
      # Connect to the router's LAN socket
      "-netdev socket,id=lan,connect=127.0.0.1:${toString routerLanPort}"
      "-device virtio-net-pci,netdev=lan"
    ];
  };

  networking = {
    useDHCP = false;
    interfaces.eth0.useDHCP = true;
  };

  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [
    rustup
    curl
    tcpdump
    iproute2
  ];

  system.stateVersion = "23.05";
}
