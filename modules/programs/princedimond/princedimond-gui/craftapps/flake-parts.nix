{ ... }:
{
  flake-file.inputs = {
    nix-craftapps = {
         url = "github:olafkfreund/nix-craftapps";
         inputs.nixpkgs.follows = "nixpkgs";
       };
    solidcraft = {
      url = "github:tangency-labs/solidcraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
