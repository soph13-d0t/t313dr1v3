{ config, lib, pkgs, ... }:
let
  cfg = config.services.t313dr1v3;
  toEnv = import ./to-env.nix { inherit lib; };
in
{
  options.services.t313dr1v3 = {
    enable = lib.mkEnableOption "t313dr1v3 Telegram-backed cloud storage server (user service)";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.t313dr1v3;
      defaultText = lib.literalExpression "pkgs.t313dr1v3";
      description = "t313dr1v3 package to run (requires the t313dr1v3 flake overlay).";
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        options = import ./generated-options.nix { inherit lib; };
      };
      default = { };
      description = "t313dr1v3 settings, injected as T313DR1V3_ environment variables. Only explicitly set values are passed; the daemon applies its own defaults otherwise. See `just nix-generate` and internal/config for the full schema.";
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "~/.secrets/t313dr1v3.env";
      description = "File with T313DR1V3_ assignments for secrets such as database.url and security keys. Takes precedence over settings.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.user.services.t313dr1v3 = {
      Unit = {
        Description = "t313dr1v3 Telegram-backed cloud storage server";
        After = [ "network.target" ];
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
      Service = {
        ExecStart = "${cfg.package}/bin/t313dr1v3 run";
        Restart = "on-failure";
        Environment = lib.mapAttrsToList (name: value: "${name}=${value}") (toEnv cfg.settings);
      }
      // lib.optionalAttrs (cfg.environmentFile != null) {
        EnvironmentFile = cfg.environmentFile;
      };
    };
  };
}
