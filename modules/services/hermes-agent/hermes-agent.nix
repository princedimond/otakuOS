{ inputs, ... }:
{
  flake.modules.nixos.hermes-agent =
    { pkgs, config, ... }:
    let
      llama_model = "AtomicChat/Qwen4-35b-A3B-Uncensored-GGUF:Q4_K_M";
    in
    {
      age.secrets.hermesenv.file = ../../../secrets/hermes-env.age;

      imports = [ inputs.hermes-agent.nixosModules.default ];
      services.hermes-agent = {
        enable = true;
        settings = {
          model = {
            provider = "custom";
            base_url = "http://10.100.0.103:8080/v1";
            default = "${llama_model}"; # from curl http://localhost:8080/v1/models
            context_length = 120000;
            supports_vision = false;
            key_env = "LLAMA_API_KEY";
          };

          providers.custom = {
            request_timeout_seconds = 315360000;
            stale_timeout_seconds = 315360000;
          };
          compression = {
            enabled = true;
            threshold = 0.85;
            context_timeout_seconds = 3600;
            context_total_ceiling_seconds = 7200;
            hygiene_timeout_seconds = 900;
            hygiene_total_ceiling_seconds = 3600;
          };
          auxiliary.compression = {
            model = "${llama_model}";
            base_url = "http://10.100.0.103:8080/v1";
            api_key = "\${LLAMA_API_KEY}";
            timeout = 86400;
            no_progress_timeout = 86400;
            reasoning_effort = "none";
          };
          agent = {
            gateway_timeout = 0;
            gateway_timeout_warning = 3600;
            session_stall_timeout = 1800;
            local_stream_stale_timeout = 315360000;
            turn_liveness.timeout_s = 0;
          };
          web = {
            search_backend = "searxng";
          };
          platforms.discord.home_channel = {
            platform = "discord";
            chat_id = "1584083826903220234";
            name = "bot-spam";
          };

        };
        environmentFiles = [ config.age.secrets.hermesenv.path ];
        addToSystemPackages = true;
      };

      systemd.services.hermes-dashboard = {
        description = "Hermes Agent web dashboard";
        after = [
          "network.target"
          "hermes-agent.service"
        ];
        wantedBy = [ "multi-user.target" ];

        environment = {
          HERMES_HOME = "${config.services.hermes-agent.stateDir}/.hermes";
        };

        serviceConfig = {
          Type = "simple";
          User = config.services.hermes-agent.user;
          Group = config.services.hermes-agent.group;
          ExecStart = "${config.services.hermes-agent.package}/bin/hermes dashboard --host 10.10.0.140 --port 9121 --no-open";
          Restart = "always";
          RestartSec = 5;

          NoNewPrivileges = true;
          ProtectSystem = "strict";
          PrivateTmp = true;
          ReadWritePaths = [ config.services.hermes-agent.stateDir ];
        };
      };
    };
}
