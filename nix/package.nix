{
  lib,
  stdenvNoCC,
  qt6Packages,
}:

stdenvNoCC.mkDerivation {
  pname = "fuleco-shell";
  version = lib.strings.removeSuffix "\n" (builtins.readFile ../VERSION);
  src = lib.cleanSource ../.;

  nativeBuildInputs = [ qt6Packages.qtshadertools ];
  dontWrapQtApps = true;

  buildPhase = ''
    runHook preBuild
    qsb \
      --glsl "100 es,120,150" \
      --hlsl 50 \
      --msl 12 \
      -o dotfiles/quickshell/shaders/marathon-noise.frag.qsb \
      dotfiles/quickshell/shaders/marathon-noise.frag
    runHook postBuild
  '';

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
