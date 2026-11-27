{ ... }:
{
  flake.modules.nixos.princedimond-gui =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        trilium-notes
      ];
    };

    /*
  flake.modules.homeManager.princedimond-gui = {
      };
    };
  };
  */
}
