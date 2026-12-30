{ config, inputs, pkgs, ... }:
let
  pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  adminMxid = "@hakira:${config.matrix-domain}";

  useGoolm = pkg:
    if pkgs.lib.functionArgs pkg.override ? withGoolm
    then pkg.override { withGoolm = true; }
    else pkg;

  homeserver = {
    address = "http://127.0.0.1:6167";
    domain = config.matrix-domain;
  };
in
{
  ### WHATSAPP bridge
  services.mautrix-whatsapp.package = useGoolm pkgs-unstable.mautrix-whatsapp;
  sops.secrets."mautrix/whatsapp_pickle_key".sopsFile = ../../../secrets/matrix.yaml;
  sops.secrets."mautrix/doublepuppet_as_token".sopsFile = ../../../secrets/matrix.yaml;

  sops.templates."mautrix-whatsapp.env" = {
    content = ''
      MAUTRIX_WHATSAPP_PICKLE_KEY=${config.sops.placeholder."mautrix/whatsapp_pickle_key"}
      DOUBLE_PUPPET_AS_TOKEN=${config.sops.placeholder."mautrix/doublepuppet_as_token"}
    '';
    restartUnits = [ "mautrix-whatsapp.service" ];
  };

  services.mautrix-whatsapp = {
    environmentFile = config.sops.templates."mautrix-whatsapp.env".path;
    enable = true;

    settings = {
      inherit homeserver;
      encryption = {
        allow = true;
        default = true;
        msc4190 = true;
        self_sign = true;
        pickle_key = "$MAUTRIX_WHATSAPP_PICKLE_KEY";
      };

      double_puppet.secrets."${config.matrix-domain}" = "as_token:$DOUBLE_PUPPET_AS_TOKEN";

      appservice = {
        address = "http://127.0.0.1:29318";
        hostname = "127.0.0.1";
        port = 29318;
        bot.username = "wabot";
      };

      backfill = {
        enabled = true;
        max_initial_messages = 200;
      };

      network.history_sync.max_initial_conversations = 30;

      bridge = {
        cleanup_on_logout = {
          enabled = true;
          manual = {
            private = "delete";
            relayed = "delete";
            shared_no_users = "delete";
            shared_has_users = "nothing";
          };
        };

        permissions = {
          "*" = "relay";
          "${config.matrix-domain}" = "user";
          "${adminMxid}" = "admin";
        };
      };
    };
  };
  ### SIGNAL bridge
  # services.mautrix-signal.package = pkgs-unstable.mautrix-signal;
  services.mautrix-signal.package = useGoolm pkgs-unstable.mautrix-signal;
  sops.secrets."mautrix/signal_pickle_key".sopsFile = ../../../secrets/matrix.yaml;
  sops.templates."mautrix-signal.env" = {
    content = ''
      MAUTRIX_SIGNAL_PICKLE_KEY=${config.sops.placeholder."mautrix/signal_pickle_key"}
      DOUBLE_PUPPET_AS_TOKEN=${config.sops.placeholder."mautrix/doublepuppet_as_token"}
    '';
    restartUnits = [ "mautrix-signal.service" ];
  };

  services.mautrix-signal = {
    environmentFile = config.sops.templates."mautrix-signal.env".path;

    enable = true;
    settings = {
      inherit homeserver;
      encryption = {
        allow = true;
        default = true;
        msc4190 = true;
        self_sign = true;
        pickle_key = "$MAUTRIX_SIGNAL_PICKLE_KEY";
      };
      backfill = {
        enabled = true;
        max_initial_messages = 200;
      };
      double_puppet.secrets."${config.matrix-domain}" = "as_token:$DOUBLE_PUPPET_AS_TOKEN";

      appservice = {
        address = "http://127.0.0.1:29328";
        hostname = "127.0.0.1";
        port = 29328;
        bot.username = "sgbot";
      };
      bridge = {
        cleanup_on_logout = {
          enabled = true;
          manual = {
            private = "delete";
            relayed = "delete";
            shared_no_users = "delete";
            shared_has_users = "nothing";
          };
        };

        permissions = {
          "*" = "relay";
          "${config.matrix-domain}" = "user";
          "${adminMxid}" = "admin";
        };
      };
    };
  };

  systemd.services.mautrix-whatsapp = {
    after = [ "continuwuity.service" ];
    wants = [ "continuwuity.service" ];
  };
  systemd.services.mautrix-signal = {
    after = [ "continuwuity.service" ];
    wants = [ "continuwuity.service" ];
  };
}
