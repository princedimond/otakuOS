{ inputs, ... }:
{
  flake.modules.nixos.PD-MXL9113RDX = {
    networking.hostName = "PD-MXL9113RDX";

    services.automatic-timezoned.enable = false;
    time.timeZone = "America/Chicago";

    imports = with inputs.self.modules.nixos; [
      system-cli
      impermanence

      #Containers
      forgejo
      caddy
      netbird
      netbird-sync
    ];

    home-manager.sharedModules = with inputs.self.modules.homeManager; [
      system-cli
    ];
  };
}
