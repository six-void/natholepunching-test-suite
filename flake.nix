{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = nixpkgs.lib;

      backbonePort = 5000;

      makeRouter = { hostName, lanPort }:
        lib.nixosSystem {
          inherit system;
          specialArgs = { inherit lanPort backbonePort; };
          modules = [
            ./router.nix
            { networking.hostName = hostName; }
          ];
        };

      makeClient = { hostName, routerLanPort }:
        lib.nixosSystem {
          inherit system;
          specialArgs = { inherit routerLanPort; };
          modules = [
            ./client.nix
            { networking.hostName = hostName; }
          ];
        };

      makeRelay =
        lib.nixosSystem {
          inherit system;
          specialArgs = { inherit backbonePort; };
          modules = [
            ./relay.nix
            { networking.hostName = "relay"; }
          ];
        };

    in {
      nixosConfigurations.router1 = makeRouter { hostName = "router1"; lanPort = 6001; };
      nixosConfigurations.router2 = makeRouter { hostName = "router2"; lanPort = 6002; };
      nixosConfigurations.client1 = makeClient { hostName = "client1"; routerLanPort = 6001; };
      nixosConfigurations.client2 = makeClient { hostName = "client2"; routerLanPort = 6002; };
      nixosConfigurations.relay = makeRelay;

      packages.x86_64-linux.default = pkgs.symlinkJoin {
        name = "all-vms";
        paths = [
          self.nixosConfigurations.router1.config.system.build.vm
          self.nixosConfigurations.router2.config.system.build.vm
          self.nixosConfigurations.client1.config.system.build.vm
          self.nixosConfigurations.client2.config.system.build.vm
          self.nixosConfigurations.relay.config.system.build.vm
        ];
      };
    };
}
