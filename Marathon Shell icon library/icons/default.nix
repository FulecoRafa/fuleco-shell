{ lib
, stdenvNoCC
, librsvg
, gtk3
, hicolor-icon-theme
, breezeIcons
, adwaita-icon-theme
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "fuleco-icon-theme";
  version = "2.0.0";

  src = ./.;

  nativeBuildInputs = [ librsvg gtk3 ];
  propagatedBuildInputs = [ hicolor-icon-theme breezeIcons adwaita-icon-theme ];

  dontConfigure = true;
  dontWrapQtApps = true;

  buildPhase = ''
    runHook preBuild
    sh build-png.sh Fuleco       "#f1f1e3"
    sh build-png.sh Fuleco-Light "#14140e"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/icons
    cp -r Fuleco Fuleco-Light $out/share/icons/
    install -Dm644 manifest.yaml $out/share/fuleco-shell/icons/manifest.yaml
    install -Dm644 icons.json    $out/share/fuleco-shell/icons/icons.json
    install -Dm644 FIcon.qml     $out/share/fuleco-shell/qml/FIcon.qml
    for t in Fuleco Fuleco-Light; do
      gtk-update-icon-cache -f -t $out/share/icons/$t
    done
    runHook postInstall
  '';

  meta = {
    description = "Fuleco Shell icon theme, 16x16 grid, GTK + Qt/KDE aliases";
    license = lib.licenses.cc-by-sa-40;
    platforms = lib.platforms.linux;
  };
})
