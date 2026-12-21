{ inputs, ... }:
{
  flake.modules.nixos.PD-MXL9113RDX =
    { pkgs, config, ... }:
    {
      imports = with inputs.self.modules.nixos; [
        disko-encrypted-swap
      ];

      disko.device = "/dev/disk/by-id/nvme-KBG30ZMV256G_TOSHIBA_29GPCEEMPZXP_1";
    };
}
