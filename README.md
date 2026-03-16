# deepfilternet-nix

[DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) nix packages

## Motivation

[DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) can be packaged on Nix both from sources and from upstream precompiled assets.
This repository exists as a practical step in DeepFilterNet nixification:
- provide reusable flake packages now;
- keep packaging logic separated and ready to migrate into nixpkgs layout later;
- keep a precompiled fallback package where useful.

## What This Is

`deepfilternet-nix` is currently a flake with two packages:
- `deepfilternet`: pure source build of the Rust `deep-filter` CLI from upstream GitHub sources;
- `deepfilternet-bin`: precompiled DeepFilterNet release asset from GitHub.

The default package is `deepfilternet` (source build).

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
    packages.${system}.default = deepfilternet-nix.packages.${system}.deepfilternet;
  };
}
```

### Run DeepFilterNet directly (source build, default app)

```bash
nix run github:AleAndForCode/deepfilternet-nix
```

### Run precompiled binary package

```bash
nix run github:AleAndForCode/deepfilternet-nix#deepfilternet-bin
```

### Dev shell

Use the flake dev shell for local testing of both packages:

```bash
nix develop
```

Inside the shell, this tool is available:
- `deep-filter`

## Use a Different DeepFilterNet Version (Override)

Source package parameters:
- `deepfilternetVersion`
- `deepfilternetSrcHash`
- `deepfilternetCargoHash`

Binary package parameters:
- `deepfilternetVersion`
- `deepfilternetHashes` (per-system fixed-output hashes)

Example override from another flake:

```nix
{
  inputs.deepfilternet-nix.url = "github:AleAndForCode/deepfilternet-nix";

  outputs = { self, nixpkgs, deepfilternet-nix, ... }:
  let
    system = "x86_64-linux";
    custom = deepfilternet-nix.packages.${system}.deepfilternet.override {
      deepfilternetVersion = "0.5.6";
      deepfilternetSrcHash = "sha256-REPLACE_WITH_REAL_HASH";
      deepfilternetCargoHash = "sha256-REPLACE_WITH_REAL_HASH";
    });
  in {
    packages.${system}.default = custom;
  };
}
```

## Project Goals

Submit `deepfilternet` to nixpkgs with proper nixpkgs layout and review quality.

This repository serves as the DeepFilterNet nixification workspace.
