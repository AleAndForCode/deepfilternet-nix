{
  description = "DeepFilterNet Nix flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [
      "x86_64-linux"
      "aarch64-linux"
      "armv7l-linux"
    ] (system:
      let
        pkgs = import nixpkgs { inherit system; };
        deepfilternetVersion = "0.5.6";
        deepfilternetHashes = {
          x86_64-linux = "sha256-cHdeJR7uRMDyRRoegzMmz4vLvjBNPnzRKFHm/Ocu99o=";
          aarch64-linux = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
          armv7l-linux = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
        };
        deepfilternetSrcHash = "sha256-5bYbfO1kmduNm9YV5niaaPvRIDRmPt4QOX7eKpK+sWY=";
        deepfilternetCargoHash = "sha256-I0hY2WmaHu/HKQJHyZp0C6wIi0++w5dFeExVMyhInJY=";

        deepfilternet-bin = pkgs.callPackage ./pkgs/deepfilternet-bin.nix {
          inherit deepfilternetVersion deepfilternetHashes;
        };
        deepfilternet = pkgs.callPackage ./pkgs/deepfilternet.nix {
          inherit deepfilternetVersion deepfilternetSrcHash deepfilternetCargoHash;
        };
      in {
        packages = {
          inherit deepfilternet deepfilternet-bin;
          default = deepfilternet;
        };

        apps.default = {
          type = "app";
          program = "${deepfilternet}/bin/deep-filter";
        };

        devShells.default = pkgs.mkShell {
          packages = [ deepfilternet deepfilternet-bin ];
        };
      }
    );
}
