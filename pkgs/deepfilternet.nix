{ lib
, stdenv
, fetchFromGitHub
, rustPlatform
, pkg-config
, alsa-lib
, deepfilternetVersion ? "0.5.6"
, deepfilternetSrcHash ? "sha256-5bYbfO1kmduNm9YV5niaaPvRIDRmPt4QOX7eKpK+sWY="
, deepfilternetCargoHash ? lib.fakeHash
}:

let
  baseFeatures = [
    "bin"
    "tract"
    "wav-utils"
    "transforms"
    "default-model"
  ];

  buildFeatures =
    baseFeatures
    ++ lib.optionals (stdenv.hostPlatform.isLinux && !stdenv.hostPlatform.isMusl) [ "use-jemalloc" ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "deepfilternet";
  version = deepfilternetVersion;

  src = fetchFromGitHub {
    owner = "Rikorose";
    repo = "DeepFilterNet";
    rev = "v${finalAttrs.version}";
    hash = deepfilternetSrcHash;
  };

  cargoPatches = [
    # Fix compilation with Rust >= 1.80 for v0.5.6 lockfile.
    ./cargo-lock-bump-time.patch
  ];

  cargoHash = deepfilternetCargoHash;

  buildAndTestSubdir = "libDF";

  cargoBuildFlags = [
    "--package" "deep_filter"
    "--bin" "deep-filter"
  ];

  buildFeatures = buildFeatures;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ alsa-lib ];

  # Upstream has tests, but they are slower and not needed for packaging iteration.
  doCheck = false;

  meta = with lib; {
    description = "Noise suppression using deep filtering (source-built deep-filter CLI)";
    homepage = "https://github.com/Rikorose/DeepFilterNet";
    license = [ licenses.mit licenses.asl20 ];
    mainProgram = "deep-filter";
    platforms = platforms.linux;
    sourceProvenance = [ sourceTypes.fromSource ];
  };
})
