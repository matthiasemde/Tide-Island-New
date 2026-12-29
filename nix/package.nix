{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  curl,
  fontconfig,
  freetype,
  harfbuzz,
  libglvnd,
  libxkbcommon,
  pipewire,
  systemd,
  utf8proc,
  wayland,
}:
stdenv.mkDerivation {
  pname = "tide-island-new";
  version = "1.0";
  src = lib.cleanSource ../.;

  nativeBuildInputs = [cmake ninja pkg-config];
  buildInputs = [
    curl
    fontconfig
    freetype
    harfbuzz
    libglvnd
    libxkbcommon
    pipewire
    systemd
    utf8proc
    wayland
  ];
  cmakeFlags = [
    "-DTIDE_BUILD_SETTINGS=OFF"
    "-DTIDE_BUILD_VULKAN=OFF"
  ];

  # Home Manager supplies the unit; the optional Spotify installer needs Python.
  postInstall = ''
    rm "$out/lib/systemd/user/tide-island-new.service"
    rm "$out/bin/tide-island-new-spotify-setup" "$out/share/tide-island-new/spicetify/tide-island.js"
  '';

  meta = {
    mainProgram = "tide-island-new";
    platforms = ["x86_64-linux"];
    license = lib.licenses.gpl3Only;
  };
}
