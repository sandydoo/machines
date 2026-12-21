{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
}:

# The source build needs Xcode and the Developer ID signature, and macOS
# binds the app's grants to the signature, so this package uses the signed
# and notarized release bundle (as airband does), not a source build.
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "splash-app";
  version = "1.9.0";

  src = fetchurl {
    url = "https://github.com/incoai/splash/releases/download/${finalAttrs.version}/Splash-${finalAttrs.version}.dmg";
    name = "Splash-${finalAttrs.version}.dmg";
    hash = "sha256-YAaGB4IDp1JORxhEuDgpeect9MGbDIUX7kgTDfbCTzw=";
  };

  nativeBuildInputs = [ _7zz ];

  # The image is APFS, which undmg cannot read. -sns- stops 7zz from writing
  # extended attributes as extra files, which breaks the code signature.
  unpackCmd = "7zz x -snld -sns- $curSrc";

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R Splash.app $out/Applications/
    runHook postInstall
  '';

  # Any change to the bundle breaks its code signature.
  dontFixup = true;

  meta = {
    description = "Splash desktop app for local inference";
    changelog = "https://github.com/incoai/splash/releases/tag/${finalAttrs.version}";
    homepage = "https://github.com/incoai/splash";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
  };
})
