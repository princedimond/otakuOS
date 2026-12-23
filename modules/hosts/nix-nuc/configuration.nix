{ inputs, ... }:
{
  flake.modules.nixos.nix-nuc = {
    networking.hostName = "nix-nuc";

    imports = with inputs.self.modules.nixos; [
      system-cli
      impermanence
      hermes-agent
      searxng
      podman
      caddy
      netbird
    ];

    home-manager.sharedModules = with inputs.self.modules.homeManager; [
      system-cli
    ];
  };
}
