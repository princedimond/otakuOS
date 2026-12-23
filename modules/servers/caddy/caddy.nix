{ ... }:
{
  flake.modules.nixos.caddy =
    { config, lib, options, ... }:
    {
      config = lib.mkMerge [
        {
          networking.firewall.allowedTCPPorts = [
            80
            443
          ];

          age.secrets.cloudflare-api.file = ../../../secrets/cloudflare-api.age;

          security.acme = {
            acceptTerms = lib.mkDefault true;
            defaults.email = lib.mkDefault "webmaster@otakuproductions.com";
            certs."netbird" = {
              domain = "netbird.otakuproductions.com";
              dnsProvider = "cloudflare";
              environmentFile = config.age.secrets.cloudflare-api.path;
              group = "caddy";
              reloadServices = [ "caddy.service" ];
            };
          };

          services.caddy = {
            enable = true;
            email = "webmaster@otakuproductions.com";

            virtualHosts = {
              "https://netbird.otakuproductions.com" = {
                useACMEHost = "netbird";
                extraConfig = ''
                  # Native gRPC (needs HTTP/2 cleartext to backend)
                  @grpc header Content-Type application/grpc*
                  reverse_proxy @grpc h2c://10.10.1.115:8081

                  # Combined server paths (relay, signal, management, OAuth2)
                  @backend path /relay* /ws-proxy/* /api/* /oauth2/*
                  reverse_proxy @backend 10.10.1.115:8081

                  # Dashboard (everything else)
                  reverse_proxy /* 10.10.1.115:8082
                '';
              };
            };
          };
        }
        (lib.optionalAttrs (options ? environment.persistence) {
          environment.persistence."/persist".directories = [
            "/var/lib/caddy"
          ];
        })
      ];
    };
}
