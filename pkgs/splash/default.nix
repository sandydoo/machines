{
  lib,
  stdenvNoCC,
  fetchurl,
  testers,
}:

# Prebuilt, signed macOS 26 release bundle: a bundled CPython plus the
# Metal engine. Its layout is relocatable (install/paths.py resolves
# everything from __file__, and writable state goes to
# ~/Library/Application Support/Splash), so the tree is copied as-is and
# `splash` is a thin wrapper, mirroring the Homebrew formula.
# Do not fix up or strip: either would break the code signatures.
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "splash";
  version = "1.9.0";

  src = fetchurl {
    url = "https://github.com/incoai/splash/releases/download/${finalAttrs.version}/splash-${finalAttrs.version}-arm64-macos26.tar.gz";
    hash = "sha256-lqQRI7RhjpAj2+qDYKQHIAiEvkuZ8WwYZSNEo5Wov+M=";
  };

  sourceRoot = "splash-${finalAttrs.version}-arm64-macos26";

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec/splash $out/bin
    cp -a . $out/libexec/splash/

    cat > $out/bin/splash <<EOF
    #!/bin/sh
    export PYTHONDONTWRITEBYTECODE=1
    exec "$out/libexec/splash/python/bin/python3" -s -u "$out/libexec/splash/install/launcher.py" "\$@"
    EOF
    chmod 0755 $out/bin/splash

    install -Dm644 install/completions/_splash $out/share/zsh/site-functions/_splash
    install -Dm644 install/completions/splash.bash $out/share/bash-completion/completions/splash
    install -Dm644 install/completions/splash.fish $out/share/fish/vendor_completions.d/splash.fish
    runHook postInstall
  '';

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    inherit (finalAttrs) version;
  };

  meta = {
    description = "Local inference engine, built around the model";
    changelog = "https://github.com/incoai/splash/releases/tag/${finalAttrs.version}";
    homepage = "https://github.com/incoai/splash";
    license = lib.licenses.asl20;
    mainProgram = "splash";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
