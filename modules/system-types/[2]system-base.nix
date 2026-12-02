{ inputs, ... }:
{
  flake.modules.nixos.system-base = {
    imports = with inputs.self.modules.nixos; [
      princedimond
      system-core
      core_networkManager
      core_bluetooth
      agenix
    ];
  };

  flake.modules.homeManager.system-base = {
    imports = with inputs.self.modules.homeManager; [
      core_system-core
      princedimond
      agenix
    ];
  };
}
