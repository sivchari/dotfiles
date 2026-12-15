{
  lib,
  stdenv,
}:
# Event provider that feeds network throughput to SketchyBar.
stdenv.mkDerivation {
  pname = "network-load";
  version = "0.1.0";

  src = ./.;

  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -o network_load network_load.c
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 network_load $out/bin/network_load
    runHook postInstall
  '';

  meta = {
    description = "Network load event provider for SketchyBar";
    platforms = lib.platforms.darwin;
  };
}
