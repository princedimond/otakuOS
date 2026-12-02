{ inputs, ... }:
{
  flake.modules.nixos.system-desktop = {
    imports = with inputs.self.modules.nixos; [
      system-cli
      niri
      catppuccin-gui
      princedimond-gui
      zen-browser
      theme-general
      linux-cachyos
      ly
    ];
  };

  flake.modules.homeManager.system-desktop = {
    imports = with inputs.self.modules.homeManager; [
      system-cli
      catppuccin-gui
      niri
      zen-browser
      princedimond-gui
      theme-general
    ];
  };
}
