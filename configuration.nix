{ config, lib, pkgs, lanPort, ... }: {
  boot.kernelPackages = pkgs.linuxPackages_5_15;

  users.groups.admin = {};
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    password = "admin";
    group = "admin";
  };

  virtualisation.vmVariant = {
    virtualisation = {
      memorySize = 2048;
      cores = 3;
      graphics = false;
      qemu.networkingOptions = lib.mkForce [
        "-netdev user,id=wan,net=10.0.2.0/24,host=10.0.2.2,dns=10.0.2.3"
        "-device virtio-net-pci,netdev=wan"
        "-netdev socket,id=lan,listen=:${toString lanPort}"
        "-device virtio-net-pci,netdev=lan"
      ];
    };
  };

  boot.kernel.sysctl = {
    "net.ipv4.conf.all.forwarding" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  networking = {
    useDHCP = false;
    interfaces = {
      eth0.useDHCP = true;
      eth1.ipv4.addresses = [{
        address      = "192.168.100.1";
        prefixLength = 24;
      }];
    };
    nat = {
      enable             = true;
      externalInterface  = "eth0";
      internalInterfaces = [ "eth1" ];
      internalIPs        = [ "192.168.100.0/24" ];
    };
    firewall = {
      enable           = true;
      allowedTCPPorts  = [ 22 ];
      interfaces.eth1.allowedUDPPorts = [ 53 67 ];
    };
  };

  services.dnsmasq = {
    enable = true;
    settings = {
      interface       = "eth1";
      bind-interfaces = true;
      dhcp-range      = "192.168.100.100,192.168.100.200,24h";
      dhcp-option     = [ "3,192.168.100.1" "6,192.168.100.1" ];
    };
  };

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
  };

  environment.systemPackages = with pkgs; [
    htop
    tcpdump
    iproute2
    iptables
  ];

  system.stateVersion = "23.05";
}
