{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = nixpkgs.lib;

      makeRouter = { hostName, lanPort }: lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix
          {
            networking.hostName = hostName;
            virtualisation.vmVariant.virtualisation.qemu.networkingOptions = lib.mkForce [
              "-netdev user,id=wan,net=10.0.2.0/24,host=10.0.2.2,dns=10.0.2.3"
              "-device virtio-net-pci,netdev=wan"
              "-netdev socket,id=lan,listen=:${toString lanPort}"
              "-device virtio-net-pci,netdev=lan"
            ];
          }
        ];
      };
    in
    {
      nixosConfigurations.router1 = makeRouter { hostName = "router1"; lanPort = 4321; };
      nixosConfigurations.router2 = makeRouter { hostName = "router2"; lanPort = 4322; };

      packages.x86_64-linux.default = pkgs.symlinkJoin {
        name = "all-vms";
        paths = [
          self.nixosConfigurations.router1.config.system.build.vm
          self.nixosConfigurations.router2.config.system.build.vm
        ];
      };
    };
}
