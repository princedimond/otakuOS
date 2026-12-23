{ inputs, ... }:
{
  flake.modules.nixos.system-workstation = {
    imports = with inputs.self.modules.nixos; [
      system-desktop
    ];
  };

  flake.modules.homeManager.system-workstation = {
    imports = with inputs.self.modules.homeManager; [
      system-desktop
    ];
  };
}
