{package}: {
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption types;
  cfg = config.services.tide-island-new;
  # Lowercase WmInfo::get_name values from src/backend/wminfo/detect.cpp.
  compositors = [
    "hyprland"
    "niri"
    "sway"
    "river"
    "wayfire"
    "labwc"
    "dwl"
    "kwin"
    "cosmic"
    "weston"
  ];

  # Config::init writes back missing keys, so even partial overrides need a
  # complete TideConfig in the read-only store.
  settingsType = defaults: let
    field = type: default: mkOption {inherit type default;};
  in
    types.submodule {
      options = {
        zone = field types.ints.s16 (defaults.zone or 40);
        anchor_top = field types.ints.s16 (defaults.anchor_top or 2);
        color = field (types.strMatching "#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?") (defaults.color or "#00000044");
        fps = field types.ints.u16 (defaults.fps or 0);
        blur = field types.bool (defaults.blur or true);
        twenty_four_h = field types.bool (defaults.twenty_four_h or false);
        custom_items =
          field (types.addCheck (types.listOf (types.ints.between 0 4))
            (items: builtins.length items <= 5)) (defaults.custom_items or [0 1 2]);
        custom_interval = field (types.ints.between 1 3600) (defaults.custom_interval or 1);
        custom_workspaces = field (types.ints.between 1 10) (defaults.custom_workspaces or 5);
        custom_gap = field (types.ints.between 0 40) (defaults.custom_gap or 14);
      };
    };
  directory = ".config/Tide Island";
in {
  options.services.tide-island-new = {
    enable = lib.mkEnableOption "Tide Island";
    package = mkOption {
      type = types.package;
      default = package;
      description = "Tide Island package to run.";
    };
    autostart = mkOption {
      type = types.bool;
      default = true;
      description = "Start Tide Island with the Wayland graphical session.";
    };
    settings = mkOption {
      type = settingsType {};
      default = {};
      description = "Shared Tide Island JSON settings.";
    };
    compositorSettings = mkOption {
      type = types.attrsOf (settingsType cfg.settings);
      default = {};
      description = "Settings overriding shared values by lowercase compositor name.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.all (name: builtins.elem name compositors) (builtins.attrNames cfg.compositorSettings);
        message = "Tide Island compositorSettings keys must be one of: ${lib.concatStringsSep ", " compositors}.";
      }
    ];
    home.packages = [cfg.package];
    home.file =
      {
        "${directory}/config.json".text = builtins.toJSON cfg.settings;
      }
      // lib.genAttrs' compositors (name:
        lib.nameValuePair "${directory}/config_${name}.json" {
          text = builtins.toJSON (cfg.compositorSettings.${name} or cfg.settings);
        });

    systemd.user.services.tide-island-new = {
      Unit = {
        Description = "Tide Island";
        PartOf = ["graphical-session.target"];
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        ExecStart = lib.getExe' cfg.package "tide-island-new";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = lib.optional cfg.autostart "graphical-session.target";
    };
  };
}
