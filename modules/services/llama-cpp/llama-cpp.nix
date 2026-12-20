{ inputs, ... }:
{
  flake.modules.nixos.llama-cpp =
    { pkgs, ... }:
    {

      nix.settings.substituters = [ "https://llama-cpp.cachix.org" ];
      nix.settings.trusted-public-keys = [
        "llama-cpp.cachix.org-1:H75X+w83wUKTIPSO1KWy9ADUrzThyGs8P5tmAbkWhQc="
      ];

      networking.firewall.allowedTCPPorts = [ 8080 ];

      age.secrets.llama-key = {
        file = ../../../secrets/llama-key.age;
      };

      environment.systemPackages = with pkgs; [
        inputs.llama-cpp.packages.x86_64-linux.cuda
      ];
    };
}
