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
  version = "3.8.1";

  # The release service names each file by its SHA-256.
  src = fetchurl {
    url = "https://anoma.ly/release/hex/files/dc6046879d69053b1766a3e4dd67eaa85726104b294eae6ef82be9555740a648/Hex.zip";
    hash = "sha256-3GBGh51pBTsXZqPk3WfqqFcmEEspTq5u+CvpVVdApkg=";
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
