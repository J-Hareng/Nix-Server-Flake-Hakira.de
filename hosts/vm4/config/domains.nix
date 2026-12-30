{ lib, ... }:

{
  options = {
    domain = lib.mkOption {
      type = lib.types.str;
      default = "hakira.de";
      description = "Main domain for the server";
    };

    matrix-domain = lib.mkOption {
      type = lib.types.str;
      default = "hakims.de";
      description = "Domain for my matrix server";
    };

    vpn-domain = lib.mkOption {
      type = lib.types.str;
      default = "ts.hakira.de";
      description = "Tailscale smart dns Domain";
    };
  };

  config = { };
}
