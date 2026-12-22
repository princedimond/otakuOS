{ inputs, ... }:
{
  flake.modules.nixos.nix-nuc =
    { pkgs, config, ... }:
    {
      imports = with inputs.self.modules.nixos; [
        disko-swap
      ];

      disko.device = "/dev/disk/by-id/ata-SPCC_Solid_State_Disk_AA230216S3025622435";
    };
}
