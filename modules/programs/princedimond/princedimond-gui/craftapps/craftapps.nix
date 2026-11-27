{ inputs, ... }:
{
  flake.modules.nixos.princedimond-gui =
    {
      ...
    }:
    {
      imports = [ inputs.nix-craftapps.nixosModules.default ];
      programs.craftapps = {
        enable = true;
        enableAll = true;
        apps.solidcraft.enable = true;
        /*
          apps.photocraft.enable = true;
          apps.photocraft.enable = true;
          apps.vectorcraft.enable = true;
          apps.lightcraft.enable = true;
          apps.pdfcraft.enable = true;
          apps.effectcraft.enable = true;
          apps.designcraft.enable = true;
          apps.filmcraft.enable = true;
          apps.gridcraft.enable = true;
          apps.soundcraft.enable = true;
          apps.cadcraft.enable = true;
          apps.wordcraft.enable = true;
          apps.deckcraft.enable = true;
        */
      };
    };
}
