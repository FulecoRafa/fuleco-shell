{ lib, stdenvNoCC }:

stdenvNoCC.mkDerivation {
  pname = "fuleco-shell";
  version = lib.strings.removeSuffix "\n" (builtins.readFile ../VERSION);
  src = lib.cleanSource ../.;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    share="$out/share/fuleco-shell"
    mkdir -p "$share"
    cp -r dotfiles themes plugins "$share/"
    cp VERSION CHANGELOG.md README.md "$share/"

    runHook postInstall
  '';

  meta = {
    description = "Marathon-inspired Hyprland and Quickshell desktop environment";
    homepage = "https://github.com/fulecorafa/fuleco-shell";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
