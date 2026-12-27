{ config, lib, pkgs, ... }:
let
  cfg = config.services.t313dr1v3;
  toEnv = import ./to-env.nix { inherit lib; };
in
{
  options.services.t313dr1v3 = {
    enable = lib.mkEnableOption "t313dr1v3 Telegram-backed cloud storage server";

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
      example = "/run/secrets/t313dr1v3.env";
      description = "File with T313DR1V3_ assignments (e.g. via sops-nix) for secrets such as database.url and security keys. Takes precedence over settings.";
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = "t313dr1v3";
      description = "User account to provision. The service does not set User=; override systemd.services.t313dr1v3.serviceConfig.User to run as this account.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "t313dr1v3";
      description = "Group account to provision. The service does not set Group=; override systemd.services.t313dr1v3.serviceConfig.Group to run as this group.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.users = lib.mkIf (cfg.user == "t313dr1v3") {
      t313dr1v3 = {
        isSystemUser = true;
        group = cfg.group;
        description = "t313dr1v3 service";
      };
    };

    users.groups = lib.mkIf (cfg.group == "t313dr1v3") {
      t313dr1v3 = { };
    };

    systemd.services.t313dr1v3 = {
      description = "t313dr1v3 Telegram-backed cloud storage server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      environment = (toEnv cfg.settings) // {
        HOME = "/var/lib/t313dr1v3";
      };
      serviceConfig =
        {
          ExecStart = "${cfg.package}/bin/t313dr1v3 run";
          StateDirectory = "t313dr1v3";
          WorkingDirectory = "/var/lib/t313dr1v3";
          Restart = "on-failure";
        }
        // lib.optionalAttrs (cfg.environmentFile != null) {
          EnvironmentFile = cfg.environmentFile;
        };
    };
  };
}
