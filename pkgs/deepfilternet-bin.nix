{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeWrapper
, alsa-lib
, deepfilternetVersion ? "0.5.6"
, deepfilternetHashes ? {
    x86_64-linux = lib.fakeHash;
    aarch64-linux = lib.fakeHash;
    armv7l-linux = lib.fakeHash;
  }
}:

let
  systems = {
    x86_64-linux = {
      asset = "deep-filter-${deepfilternetVersion}-x86_64-unknown-linux-musl";
      hash = deepfilternetHashes.x86_64-linux;
      needsPatchelf = false;
    };

    aarch64-linux = {
      asset = "deep-filter-${deepfilternetVersion}-aarch64-unknown-linux-gnu";
      hash = deepfilternetHashes.aarch64-linux;
      needsPatchelf = true;
    };

    armv7l-linux = {
      asset = "deep-filter-${deepfilternetVersion}-armv7-unknown-linux-gnueabihf";
      hash = deepfilternetHashes.armv7l-linux;
      needsPatchelf = true;
    };
  };

  selected =
    if lib.hasAttr stdenv.hostPlatform.system systems
    then systems.${stdenv.hostPlatform.system}
    else throw "deepfilternet-bin does not support ${stdenv.hostPlatform.system}";

  runtimeLibs = [ alsa-lib ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "deepfilternet-bin";
  version = deepfilternetVersion;

  src = fetchurl {
    url = "https://github.com/Rikorose/DeepFilterNet/releases/download/v${deepfilternetVersion}/${selected.asset}";
    hash = selected.hash;
  };

  nativeBuildInputs =
    [ makeWrapper ]
    ++ lib.optionals selected.needsPatchelf [ autoPatchelfHook ];

  buildInputs = runtimeLibs;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/${finalAttrs.pname}" "$out/bin"
    install -m0755 "$src" "$out/share/${finalAttrs.pname}/deep-filter"

    makeWrapper "$out/share/${finalAttrs.pname}/deep-filter" "$out/bin/deep-filter" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Prebuilt DeepFilterNet command-line binary";
    homepage = "https://github.com/Rikorose/DeepFilterNet";
    license = licenses.mit;
    mainProgram = "deep-filter";
    platforms = builtins.attrNames systems;
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
})
