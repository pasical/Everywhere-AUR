{
  description = "Everywhere Linux release packages";
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  outputs = { nixpkgs, ... }:
    let packages = import ./default.nix { pkgs = nixpkgs.legacyPackages.x86_64-linux; };
    in {
      packages.x86_64-linux = packages // { default = packages.everywhere-bin; };
    };
}
