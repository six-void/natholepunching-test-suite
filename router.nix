# Router VM: simulates a home router.
# - Gets its WAN IP via DHCP from host (just like your home router gets one from your ISP)
# - NATs the private LAN subnet behind that WAN IP
# - Hands out DHCP to the client on its LAN
{ lib, pkgs, lanPort, hostPort, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_5_15;

  virtualisation.vmVariant.virtualisation = {
    memorySize = 512;
    cores      = 1;
    graphics   = false;
    qemu.networkingOptions = lib.mkForce [
      # WAN: connect to host backbone socket
      "-netdev socket,id=wan,connect=127.0.0.1:${toString hostPort}"
      "-device virtio-net-pci,netdev=wan"
      # LAN: listen for client VM
      "-netdev socket,id=lan,listen=:${toString lanPort}"
      "-device virtio-net-pci,netdev=lan"
    ];
  };

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

  networking = {
    useDHCP = false;
    interfaces = {
      # WAN — DHCP from host, just like a real home router getting an IP from ISP
      eth0.useDHCP = true;
      # LAN — static, this is the gateway for the client
      eth1.ipv4.addresses = [{
        address      = "192.168.100.1";
        prefixLength = 24;
      }];
    };
    nat = {
      enable             = true;
      externalInterface  = "eth0";
      internalInterfaces = [ "eth1" ];
    };
    firewall = {
      enable = true;
      # Allow SSH from LAN for debugging
      allowedTCPPorts = [ 22 ];
      interfaces.eth1.allowedUDPPorts = [ 53 67 ];
    };
  };

  # Hand out IPs to the client, point it back at this router as its gateway/DNS
  services.dnsmasq = {
    enable   = true;
    settings = {
      interface       = "eth1";
      bind-interfaces = true;
      dhcp-range      = "192.168.100.100,192.168.100.200,24h";
      dhcp-option     = [ "3,192.168.100.1" "6,192.168.100.1" ];
    };
  };

  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [ tcpdump iproute2 iptables ];

  system.stateVersion = "23.05";
}
