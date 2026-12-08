{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

# The macOS build needs Xcode's actool and the Anomaly Developer ID signature.
# Hex installs its microphone driver only when Anomaly signed it, and macOS
# binds privacy grants to the signature, so this package uses the release
# bundle instead of a source build.
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "anomaly-hex";
  version = "3.7.0";

  # The release service names each file by its SHA-256.
  src = fetchurl {
    url = "https://anoma.ly/release/hex/files/8d1fa5ad01556bce81b991ef35d873e90aa661a84c77593587476439b8f1dba2/Hex.zip";
    hash = "sha256-jR+lrQFVa86BuZHvNdhz6QqmYahMd1k1h0dkObjx26I=";
  };

  nativeBuildInputs = [ unzip ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications $out/bin
    cp -R Hex.app $out/Applications/
    ln -s $out/Applications/Hex.app/Contents/MacOS/hex $out/bin/hex
    runHook postInstall
  '';

  # Any change to the bundle breaks its code signature.
  dontFixup = true;

  meta = {
    description = "Local voice dictation";
    homepage = "https://anoma.ly/hex/";
    changelog = "https://anoma.ly/hex/changelog";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "hex";
  };
})
