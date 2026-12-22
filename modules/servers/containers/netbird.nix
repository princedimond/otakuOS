{ inputs, ... }:
{
  flake.modules.nixos.netbird =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      imports = with inputs.self.modules.nixos; [
        podman
      ];
      age.secrets = {
        netbird-config.file = ../../../secrets/netbird.age;
      };
      virtualisation.oci-containers.containers = {
        "netbird-server" = {
          image = "docker.io/netbirdio/netbird-server:latest";
          ports = [
            "8081:80" # mgmt API + signal + relay + OAuth2 (behind Caddy)
            "3478:3478/udp" # STUN
          ];
          volumes = [
            "/tmpContainers/configs/netbird/data:/var/lib/netbird"
            "${config.age.secrets.netbird-config.path}:/etc/netbird/config.yaml:ro"
          ];
          cmd = [
            "--config"
            "/etc/netbird/config.yaml"
          ];
          environment = {
            "TZ" = "America/Chicago";
          };
          labels = {
            "io.containers.autoupdate" = "registry";
          };
          networks = [
            "netbird-internal"
          ];
          log-driver = "journald";
        };
        "netbird-dashboard" = {
          image = "docker.io/netbirdio/dashboard:latest";
          ports = [
            "8082:80" # WebUI (behind Caddy;)
          ];
          environment = {
            "TZ" = "America/New_York";
            "NETBIRD_MGMT_API_ENDPOINT" = "https://netbird.otakuproductions.com";
            "NETBIRD_MGMT_GRPC_API_ENDPOINT" = "https://netbird.otakuproductions.com";
            # OIDC — built-in IdP inside the management server (no external IdP needed)
            "AUTH_AUDIENCE" = "netbird-dashboard";
            "AUTH_CLIENT_ID" = "netbird-dashboard";
            "AUTH_CLIENT_SECRET" = "";
            "AUTH_AUTHORITY" = "https://netbird.otakuproductions.com/oauth2";
            "USE_AUTH0" = "false";
            "AUTH_SUPPORTED_SCOPES" = "openid profile email groups";
            "AUTH_REDIRECT_URI" = "/nb-auth";
            "AUTH_SILENT_REDIRECT_URI" = "/nb-silent-auth";
            "NGINX_SSL_PORT" = "443";
            "LETSENCRYPT_DOMAIN" = "none";
          };
          labels = {
            "io.containers.autoupdate" = "registry";
          };
          dependsOn = [
            "netbird-server"
          ];
          networks = [
            "netbird-internal"
          ];
          log-driver = "journald";
        };
      };
      systemd = {
        services = {
          "podman-network-netbird-internal" = {
            path = [ pkgs.podman ];
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStop = "${pkgs.podman}/bin/podman network rm -f netbird-internal";
            };
            script = ''
              podman network inspect netbird-internal || podman network create netbird-internal
            '';
            partOf = [ "podman-compose-netbird-root.target" ];
            wantedBy = lib.mkOverride 90 [ "podman-compose-netbird-root.target" ];
          };
          "podman-netbird-server" = {
            serviceConfig = {
              Restart = lib.mkOverride 90 "always";
            };
            after = [
              "podman-network-netbird-internal.service"
            ];
            wants = [
              "podman-network-netbird-internal.service"
            ];
            partOf = [ "podman-compose-netbird-root.target" ];
            wantedBy = lib.mkOverride 90 [ "podman-compose-netbird-root.target" ];
          };
          "podman-netbird-dashboard" = {
            serviceConfig = {
              Restart = lib.mkOverride 90 "always";
            };
            after = [ "podman-network-netbird-internal.service" ];
            wants = [ "podman-network-netbird-internal.service" ];
            partOf = [ "podman-compose-netbird-root.target" ];
            wantedBy = lib.mkOverride 90 [ "podman-compose-netbird-root.target" ];
          };
        };
        targets = {
          "podman-compose-netbird-root" = {
            wantedBy = [ "multi-user.target" ];
          };
        };
      };
    };
}
