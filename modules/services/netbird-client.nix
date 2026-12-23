{ ... }:
{
  flake.modules.nixos.netbird-client =
    {
      pkgs,
      config,
      lib,
      options,
      ...
    }:
    let
      hostName = config.networking.hostName;
    in
    {
      config = lib.mkMerge [
        {
          services.resolved.enable = true;

          age.secrets.netbird-setupkey.file = ../../secrets/netbird-setupkey.age;
          services.netbird.clients.${hostName} = {
            port = 51820;
            interface = "nb-client";

            login = {
              enable = true;
              setupKeyFile = config.age.secrets."netbird-setupkey".path;
            };

            config = {
              ManagementURL = {
                Scheme = "https";
                Host = "netbird.otakuproductions.com:443";
              };
            };

          };
          services.netbird.package = pkgs.unstable.netbird;
        }
        (lib.optionalAttrs (options ? environment.persistence) {
          environment.persistence."/persist".directories = [
            "/var/lib/netbird-${hostName}"
          ];
        })
      ];
    };
}
