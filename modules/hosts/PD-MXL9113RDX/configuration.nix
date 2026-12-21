{ inputs, ... }:
{
  flake.modules.nixos.PD-MXL9113RDX = {
    networking.hostName = "PD-MXL9113RDX";

    imports = with inputs.self.modules.nixos; [
      system-cli
      impermanence
    ];

    home-manager.sharedModules = with inputs.self.modules.homeManager; [
      system-cli
    ];
  };
}
