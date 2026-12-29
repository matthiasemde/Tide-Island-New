{
  pkgs,
  package,
  module,
  home-manager,
  preview,
}: let
  home = options:
    home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        module
        {
          home = {
            username = "tide";
            homeDirectory = "/home/tide";
            stateVersion = "26.05";
          };
          services.tide-island-new = options;
        }
      ];
    };
  disabled = (home {}).config;
  manual =
    (home {
      enable = true;
      autostart = false;
    }).config;
  enabled = home {
    enable = true;
    settings = {
      fps = 60;
      custom_items = [3 4];
    };
    compositorSettings.niri.custom_items = [1];
  };
  unit = enabled.config.systemd.user.services.tide-island-new;
  json = suffix:
    builtins.fromJSON enabled.config.home.file.".config/Tide Island/config${suffix}.json".text;
in {
  inherit preview;
  home-manager = assert !(disabled.systemd.user.services ? tide-island-new);
  assert !(disabled.home.file ? ".config/Tide Island/config.json");
  assert manual.systemd.user.services.tide-island-new.Install.WantedBy == [];
  assert unit.Install.WantedBy == ["graphical-session.target"];
  assert unit.Unit.ConditionEnvironment == "WAYLAND_DISPLAY";
  assert unit.Service.ExecStart == ["${package}/bin/tide-island-new"];
  assert json "_sway" == json "";
  assert (json "").custom_items == [3 4];
  assert (json "_niri").custom_items == [1];
  assert (json "_niri").fps == 60;
  assert (json "_niri").custom_gap == 14;
    enabled.activationPackage;
  package =
    pkgs.runCommand "check-tide-island" {
      defaults = manual.home.file.".config/Tide Island/config.json".text;
    } ''
      test -x ${package}/bin/tide-island-new
      test -s ${package}/share/tide-island-new/brightness-icons/static/brightness-100.png
      test ! -e ${package}/bin/tide-island-new-settings
      test ! -e ${package}/bin/tide-island-new-vulkan

      # Tide writes defaults before connecting to the (deliberately absent) display.
      export HOME="$TMPDIR" XDG_RUNTIME_DIR="$TMPDIR" WAYLAND_DISPLAY=missing
      export XDG_CURRENT_DESKTOP=niri TIDE_GFX_BACKEND=gles TIDE_EGL_AUTO_VENDOR=0
      ${package}/bin/tide-island-new >log 2>&1 || grep -F 'Failed to connect Wayland' log
      ${pkgs.lib.getExe pkgs.jq} -e --argjson expected "$defaults" '. == $expected' \
        "$HOME/.config/Tide Island/config_niri.json"
      touch "$out"
    '';
}
