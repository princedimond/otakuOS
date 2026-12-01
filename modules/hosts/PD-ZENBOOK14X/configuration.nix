{ inputs, ... }:
{
  flake.modules.nixos.PD-ZENBOOK14X = {
    networking.hostName = "PD-ZENBOOK14X";
    #time.timeZone = "America/New_York";

    imports = with inputs.self.modules.nixos; [
      system-gaming
      core_intelcpu
      impermanence
    ];

    home-manager.sharedModules = with inputs.self.modules.homeManager; [
      system-gaming
    ];
  };
}
