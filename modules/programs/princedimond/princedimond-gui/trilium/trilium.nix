{ inputs, ... }:
{
  flake.modules.nixos.princedimond-gui =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        inputs.trilium-notes.packages.x86_64-linux.desktop
      ];
    };

    /*
  flake.modules.homeManager.princedimond-gui = {
      };
    };
  };
  */
}
