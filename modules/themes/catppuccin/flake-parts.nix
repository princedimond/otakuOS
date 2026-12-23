{ ... }:
{
  flake-file.inputs = {
    catppuccin = {
      url = "github:catppuccin/nix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
