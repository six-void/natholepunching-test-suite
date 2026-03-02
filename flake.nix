{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      nixosConfigurations.router1 = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix
        ];
      };

      packages.x86_64-linux.default = pkgs.symlinkJoin {
        name = "all-vms";
        paths = [
          self.nixosConfigurations.router1.config.system.build.vm
        ];
      };

    };
}
