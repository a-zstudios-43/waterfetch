{ stdenv, lib, makeWrapper, coreutils, gnugrep, gawk, procps }:

stdenv.mkDerivation {
  pname = "waterfetch";
  version = "1.0.0";

  src = ./.;

  nativeBuildInputs = [ makeWrapper ];

  buildPhase = ''
    runHook preBuild

    $CXX -std=c++17 -O2 src/waterfetch.cpp -o waterfetch

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    mkdir -p $out/share/waterfetch

    cp waterfetch $out/bin/
    cp logos/*.txt $out/share/waterfetch/

    wrapProgram $out/bin/waterfetch \
      --set WATERFETCH_DATA_DIR "$out/share/waterfetch" \
      --prefix PATH : ${lib.makeBinPath [
        coreutils
        gnugrep
        gawk
        procps
      ]}

    runHook postInstall
  '';

  meta = {
    description = "A colourful Linux system information fetch";
    platforms = lib.platforms.linux;
    mainProgram = "waterfetch";
  };
}