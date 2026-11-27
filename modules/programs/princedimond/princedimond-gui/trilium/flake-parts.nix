{ ... }:
{
  flake-file.inputs = {
    trilium-notes = {
         url = "github:TriliumNext/Trilium/";
         inputs.nixpkgs.follows = "nixpkgs";
       };
  };
}
