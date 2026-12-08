{ lib, stdenvNoCC, makeWrapper, python3, cacert }:
stdenvNoCC.mkDerivation {
  pname = "bachelor-thesis-website";
  version = "unstable";

  src = ../web_site;

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/bachelor-thesis $out/bin
    cp -a ./. $out/share/bachelor-thesis/

    makeWrapper ${python3}/bin/python3 $out/bin/bachelor-thesis-serve \
      --set SSL_CERT_FILE ${cacert}/etc/ssl/certs/ca-bundle.crt \
      --add-flags "$out/share/bachelor-thesis/tools/ssi_server.py --root $out/share/bachelor-thesis/src --shared /tmp/bachelor-thesis-cache"

    runHook postInstall
  '';

  meta = {
    description = "Bachelor thesis website with its local preview server";
    mainProgram = "bachelor-thesis-serve";
    platforms = lib.platforms.linux;
  };
}
