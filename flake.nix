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

        deepfilternet-bin = pkgs.callPackage ./pkgs/deepfilternet-bin.nix {
          inherit deepfilternetVersion deepfilternetHashes;
        };
      in {
        packages = {
          inherit deepfilternet-bin;
          default = deepfilternet-bin;
        };

        apps.default = {
          type = "app";
          program = "${deepfilternet-bin}/bin/deep-filter";
        };

        devShells.default = pkgs.mkShell {
          packages = [ deepfilternet-bin ];
        };
      }
    );
}
