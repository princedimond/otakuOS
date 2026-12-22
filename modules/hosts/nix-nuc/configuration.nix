{ inputs, ... }:
{
  flake.modules.nixos.nix-nuc = {
    networking.hostName = "nix-nuc";

    imports = with inputs.self.modules.nixos; [
      system-cli
      impermanence
    ];

    home-manager.sharedModules = with inputs.self.modules.homeManager; [
      system-cli
    ];
  };
}
