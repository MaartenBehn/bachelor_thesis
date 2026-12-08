{ config, lib, pkgs, ... }:
let
  cfg = config.services.bachelor-thesis;
in {
  options.services.bachelor-thesis = {
    enable = lib.mkEnableOption "bachelor thesis website dev server";

    host = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "Host the website server binds to.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8091;
      description = "Port the website server listens on.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "Runnable website package (contains bachelor-thesis-serve).";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.bachelor-thesis = {
      description = "Bachelor thesis website";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      environment = {
        SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
      };
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} --bind ${cfg.host} --port ${toString cfg.port}";
        Restart = "on-failure";
        RestartSec = 5;
        DynamicUser = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        NoNewPrivileges = true;
      };
    };
  };
}
