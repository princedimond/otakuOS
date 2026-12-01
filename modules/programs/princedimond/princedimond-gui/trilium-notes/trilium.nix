{... }:
{
  flake.modules.nixos.triliun-notes =
    { pkgs, inputs, triliun-notes, ... }:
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
