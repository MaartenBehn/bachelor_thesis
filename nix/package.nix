{ lib, stdenvNoCC, makeWrapper, fish, python3, curl, coreutils }:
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

    makeWrapper ${fish}/bin/fish $out/bin/bachelor-thesis-serve \
      --add-flags "$out/share/bachelor-thesis/serve.fish" \
      --prefix PATH : ${lib.makeBinPath [ fish python3 curl coreutils ]}

    runHook postInstall
  '';

  meta = {
    description = "Bachelor thesis website with its local preview server";
    mainProgram = "bachelor-thesis-serve";
    platforms = lib.platforms.linux;
  };
}
