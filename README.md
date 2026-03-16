# deepfilternet-nix

[DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) nix packages

## Motivation

[DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) is currently easiest to consume on Nix via repackaged upstream release binaries.
This repository exists as an intermediate step in DeepFilterNet nixification:
- provide reusable flake packages now;
- keep packaging logic separated and ready to migrate into nixpkgs layout later;
- prepare for a pure source-based Nix build in a next step.

## What This Is

`deepfilternet-nix` is currently a flake with one package:
- `deepfilternet-bin`: precompiled DeepFilterNet release asset from GitHub.

This is **not** a pure source build yet. The package wraps upstream binaries for Linux execution.

Current packaged DeepFilterNet version in this repository:
- `0.5.6`

## Usage

### Add flake input

```nix
{
  inputs.deepfilternet-nix.url = "github:AleAndForCode/deepfilternet-nix";

  outputs = { self, nixpkgs, deepfilternet-nix, ... }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };
  in {
    packages.${system}.default = deepfilternet-nix.packages.${system}.deepfilternet-bin;
  };
}
```

### Install package from this flake

```bash
nix profile install github:AleAndForCode/deepfilternet-nix#deepfilternet-bin
```

### Run DeepFilterNet directly

```bash
nix run github:AleAndForCode/deepfilternet-nix
```

### Dev shell

Use the flake dev shell for local testing:

```bash
nix develop
```

Inside the shell, this tool is available:
- `deep-filter`

## Use a Different DeepFilterNet Version (Override)

The package is parameterized by:
- `deepfilternetVersion`
- `deepfilternetHashes` (per-system fixed-output hashes)

Example override from another flake:

```nix
{
  inputs.deepfilternet-nix.url = "github:AleAndForCode/deepfilternet-nix";

  outputs = { self, nixpkgs, deepfilternet-nix, ... }:
  let
    system = "x86_64-linux";
    custom = deepfilternet-nix.packages.${system}.deepfilternet-bin.override {
      deepfilternetVersion = "0.5.6";
      deepfilternetHashes = {
        x86_64-linux = "sha256-REPLACE_WITH_REAL_HASH";
        aarch64-linux = "sha256-REPLACE_WITH_REAL_HASH";
        armv7l-linux = "sha256-REPLACE_WITH_REAL_HASH";
      };
    });
  in {
    packages.${system}.default = custom;
  };
}
```

Tip: use a fake hash first (for example `sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=`), run a build, then replace with the hash Nix reports.

## Project Goals

1. Submit `deepfilternet-bin` to nixpkgs with proper nixpkgs layout and review quality.
2. Add a fully pure Nix package built from DeepFilterNet sources (no precompiled upstream binaries).

Until then, this repository serves as the intermediate project for DeepFilterNet nixification.
