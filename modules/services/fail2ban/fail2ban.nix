{ ... }:
{
  flake.modules.nixos.fail2ban =
    { lib, options, ... }:
    {
      config = lib.mkMerge [
        {
          services.fail2ban = {
            enable = true;

            jails.DEFAULT.settings = {
              maxretry = 3;
              findtime = "1h";
              bantime = lib.mkForce "1h";
            };

            bantime-increment = {
              enable = true;
              maxtime = "730h"; # 1 week
            };

            ignoreIP = [ "10.10.0.100" ];
          };
        }
        (lib.optionalAttrs (options ? environment.persistence) {
          environment.persistence."/persist".directories = [
            "/var/lib/fail2ban"
          ];
        })
      ];
    };
}
