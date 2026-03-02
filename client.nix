{ config, lib, pkgs, routerLanPort, ... }:
let

  dcutr = pkgs.rustPlatform.buildRustPackage {
    pname = "dcutr-example";
    version = "0.13.1";
    src = pkgs.fetchFromGitHub {
      owner = "libp2p";
      repo = "rust-libp2p";
      rev = "libp2p-v0.53.0";
      hash = "sha256-YQuAexibDiFg/o104sZOX0jtDthinQHW+74NVP0HV4g=";
    };
    buildAndTestSubdir = "examples/dcutr";
    cargoBuildFlags = [ "--bin" "dcutr-example" ];
    cargoHash = "sha256-gWuKMzhs/80T2cCUx2VAnxUSPk9TkemoB7XjsaVfkRY=";
    nativeBuildInputs = with pkgs; [ pkg-config ];
    buildInputs = with pkgs; [ openssl ];
  };  


in
{
  boot.kernelPackages = pkgs.linuxPackages_5_15;
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    password = "admin";
  };
  virtualisation.vmVariant = {
    virtualisation = {
      memorySize = 1024;
      cores = 2;
      graphics = false;
      qemu.networkingOptions = lib.mkForce [
        "-netdev socket,id=lan,connect=127.0.0.1:${toString routerLanPort}"
        "-device virtio-net-pci,netdev=lan"
      ];
    };
  };
  networking = {
    useDHCP = false;
    interfaces.eth0.useDHCP = true;
  };
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
  };
  environment.systemPackages = with pkgs; [ htop tcpdump iproute2 curl dcutr ];
  system.stateVersion = "23.05";
}
