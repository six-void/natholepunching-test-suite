{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs   = import nixpkgs { inherit system; };
      lib    = nixpkgs.lib;

      # Ports for the two router↔host backbone sockets
      hostPort1 = 5001;
      hostPort2 = 5002;

      # Ports for the router↔client sockets
      lanPort1  = 6001;
      lanPort2  = 6002;

      makeHost = lib.nixosSystem {
        inherit system;
        specialArgs = { inherit hostPort1 hostPort2; };
        modules = [
          ./host.nix
          { networking.hostName = "host"; }
        ];
      };

      makeRouter = { hostName, lanPort, hostPort }:
        lib.nixosSystem {
          inherit system;
          specialArgs = { inherit lanPort hostPort; };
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

    in {
      nixosConfigurations = {
        host    = makeHost;
        router1 = makeRouter { hostName = "router1"; lanPort = lanPort1; hostPort = hostPort1; };
        router2 = makeRouter { hostName = "router2"; lanPort = lanPort2; hostPort = hostPort2; };
        client1 = makeClient { hostName = "client1"; routerLanPort = lanPort1; };
        client2 = makeClient { hostName = "client2"; routerLanPort = lanPort2; };
      };

      packages.x86_64-linux.default = pkgs.symlinkJoin {
        name  = "all-vms";
        paths = [
          self.nixosConfigurations.host.config.system.build.vm
          self.nixosConfigurations.router1.config.system.build.vm
          self.nixosConfigurations.router2.config.system.build.vm
          self.nixosConfigurations.client1.config.system.build.vm
          self.nixosConfigurations.client2.config.system.build.vm
        ];
      };
    };
}
