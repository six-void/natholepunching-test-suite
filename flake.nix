{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = nixpkgs.lib;

      makeRouter = { hostName, lanPort }: lib.nixosSystem {
        inherit system;
        specialArgs = { inherit lanPort; };
        modules = [
          ./configuration.nix
          { networking.hostName = hostName; }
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
