{
  writeShellApplication,
  coreutils,
  sway-unwrapped,
  mesa,
  package,
}:
writeShellApplication {
  name = "tide-island-test-x11";
  runtimeInputs = [coreutils];
  text = ''
    : "''${DISPLAY:?Run this from a terminal inside the X11 desktop}"
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    export XAUTHORITY="''${XAUTHORITY:-$HOME/.Xauthority}"
    export HOME="$tmp" XDG_CONFIG_HOME="$tmp/.config" XDG_CACHE_HOME="$tmp/.cache"
    export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-$tmp}"
    unset WAYLAND_DISPLAY SWAYSOCK NIRI_SOCKET HYPRLAND_INSTANCE_SIGNATURE
    export WLR_BACKENDS=x11 WLR_RENDERER=pixman XDG_CURRENT_DESKTOP=sway
    export LIBGL_ALWAYS_SOFTWARE=1 LIBGL_DRIVERS_PATH=${mesa}/lib/dri
    export __EGL_VENDOR_LIBRARY_FILENAMES=${mesa}/share/glvnd/egl_vendor.d/50_mesa.json
    export TIDE_GFX_BACKEND=gles
    cat > "$tmp/sway.conf" <<'EOF'
    xwayland disable
    bindsym Ctrl+Shift+q exit
    exec ${package}/bin/tide-island-new
    EOF
    echo "Press Ctrl+Shift+Q inside Sway to exit."
    ${sway-unwrapped}/bin/sway -c "$tmp/sway.conf"
  '';
}
