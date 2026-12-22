{ ... }:
{
  flake.modules.nixos.searxng =
    { lib, ... }:
    {

      virtualisation.oci-containers.containers."searxng" = {
        image = "docker.io/searxng/searxng:latest";
        volumes = [
          "/containers/configs/searxng/:/etc/searxng"
        ];
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        ports = [
          "8885:8080"
        ];
        devices = [
          "/dev/dri:/dev/dri"
        ];
        environment = {
          "TZ" = "America/Chicago";
          #"SEARXNG_BASE_URL" = "https://search.otakuproductions.com/";
          "SEARXNG_BASE_URL" = "http://127.0.0.1:8885";
        };
      };

      systemd = {
        services = {
          "podman-searxng" = {
            serviceConfig = {
              Restart = lib.mkOverride 90 "always";
            };
            partOf = [ "podman-compose-searxng-root.target" ];
            wantedBy = lib.mkOverride 90 [ "podman-compose-searxng-root.target" ];
          };
        };

        targets = {
          "podman-compose-searxng-root" = {
            wantedBy = [ "multi-user.target" ];
          };
        };
      };

    };
}
