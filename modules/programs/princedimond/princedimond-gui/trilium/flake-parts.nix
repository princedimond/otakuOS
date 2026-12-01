{ ... }:
{
  flake-file.inputs = {
         trilium-notes.url = "github:TriliumNext/Trilium/v0.107.0";
         trilium-notes.inputs.nixpkgs.follows = "nixpkgs";
  };
}
