# Host VM: simulates the WAN/ISP.
# - Gets real internet via virbr0 (your PC's network)
# - Hands DHCP addresses to routers on the backbone (like an ISP would)
# - Forwards between router subnets so cross-NAT traffic can flow
# - Runs your rendezvous server for NAT hole punching
{ lib, pkgs, hostPort1, hostPort2, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_5_15;

  virtualisation.vmVariant.virtualisation = {
    memorySize = 1024;
    cores      = 2;
    graphics   = false;
    qemu.networkingOptions = lib.mkForce [
      # Real upstream via host bridge
      "-netdev bridge,id=wan,br=virbr0"
      "-device virtio-net-pci,netdev=wan"
      # Backbone socket for router1
      "-netdev socket,id=bb1,listen=:${toString hostPort1}"
      "-device virtio-net-pci,netdev=bb1"
      # Backbone socket for router2
      "-netdev socket,id=bb2,listen=:${toString hostPort2}"
      "-device virtio-net-pci,netdev=bb2"
    ];
  };

  boot.kernel.sysctl = {
    "net.ipv4.conf.all.forwarding" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  networking = {
    useDHCP = false;
    interfaces = {
      # WAN — get a real IP from your PC's network
      eth0.useDHCP = true;
      # Backbone interfaces — static IPs, host is the gateway
      eth1.ipv4.addresses = [{ address = "10.0.1.1"; prefixLength = 24; }];
      eth2.ipv4.addresses = [{ address = "10.0.2.1"; prefixLength = 24; }];
    };
    firewall = {
      enable          = true;
      allowedTCPPorts = [ 22 ];
      # Open the rendezvous server port — adjust to whatever port your server uses
      allowedUDPPorts = [ 9000 ];
    };
  };

  # Act as DHCP server on both backbone interfaces — hands out IPs like an ISP
  services.dnsmasq = {
    enable   = true;
    settings = {
      # Listen on both backbone interfaces only
      interface       = [ "eth1" "eth2" ];
      bind-interfaces = true;
      # Each router gets one IP in its subnet, just like an ISP allocation
      dhcp-range = [
        "10.0.1.100,10.0.1.200,24h"
        "10.0.2.100,10.0.2.200,24h"
      ];
      # Tell routers their default gateway is host
      dhcp-option = [
        "eth1:3,10.0.1.1"
        "eth2:3,10.0.2.1"
      ];
    };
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
