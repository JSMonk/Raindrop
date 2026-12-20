
{
  lib,
  stdenv,
  autoPatchelfHook,
  wrapGAppsHook4,
  cacert,
  glib,
  glib-networking,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  openssl,
  xz,
  gsettings-desktop-schemas,
  gst_all_1
}:

let
  runtimeLibraries = [
    glib
    glib-networking
    gsettings-desktop-schemas 
    gtk3
    webkitgtk_4_1
    libsoup_3
    openssl
    xz
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
  ];

in

stdenv.mkDerivation {
  pname = "raindrop";
  version = "1.0.0";

  src = ./binaries;

  dontUnpack = true;
  dontBuild = true;

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook4
  ];

  buildInputs = runtimeLibraries;

  # GIO TLS support
  GIO_EXTRA_MODULES = "${glib-networking}/lib/gio/modules";

  # System certificate bundle
  SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    mkdir -p "$out/share/applications"
    mkdir -p "$out/share/icons/hicolor/scalable/apps"

    install -Dm755 "$src/raindrop" "$out/bin/raindrop"

    install -Dm644 ${./assets/icon.svg} \
      "$out/share/icons/hicolor/scalable/apps/raindrop.svg"

    cat > "$out/share/applications/raindrop.desktop" <<EOF
    [Desktop Entry]
    Name=Raindrop
    Comment=All-in-one bookmark manager
    Exec=raindrop
    Terminal=false
    Type=Application
    Categories=Office;Utility;
    Icon=raindrop
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Raindrop desktop application";
    homepage = "https://app.raindrop.io";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "raindrop";
  };
}

