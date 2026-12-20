{ inputs, ... }:
{
  flake.modules.nixos.disko-encrypted-swap =
    { config, lib, ... }:
    {
      imports = [ inputs.disko.nixosModules.disko ];

      options.disko = {
        device = lib.mkOption {
          type = lib.types.str;
          example = "/dev/sda";
          description = "Block device to partition for this host.";
        };
      };

      config = {
        disko.devices = {
          disk.main = {
            device = config.disko.device;
            type = "disk";
            content = {
              type = "gpt";
              partitions = {
                ESP = {
                  size = "2G";
                  type = "EF00";
                  content = {
                    type = "filesystem";
                    format = "vfat";
                    mountpoint = "/boot";
                    mountOptions = [ "umask=0077" ];
                  };
                };

                swap = {
                  size = "16G";
                  content = {
                    type = "swap";
                    randomEncryption = true;
                  };
                };

                root = {
                  size = "100%";
                  content = {
                    type = "luks";
                    name = "crypted";
                    settings.allowDiscards = true; # optional, see notes
                    content = {
                      type = "btrfs";
                      extraArgs = [ "-f" ];

                      postCreateHook = ''
                        MNTPOINT=$(mktemp -d)
                        mount -t btrfs -o subvol=/ /dev/mapper/crypted "$MNTPOINT"
                        trap 'umount "$MNTPOINT"; rmdir "$MNTPOINT"' EXIT
                        btrfs subvolume snapshot -r "$MNTPOINT/@root" "$MNTPOINT/@root-empty"
                      '';

                      subvolumes = {
                        "@root" = {
                          mountpoint = "/";
                          mountOptions = [
                            "compress=zstd"
                            "noatime"
                          ];
                        };
                        "@nix-store" = {
                          mountpoint = "/nix";
                          mountOptions = [
                            "compress=zstd"
                            "noatime"
                          ];
                        };
                        "@persist" = {
                          mountpoint = "/persist";
                          mountOptions = [
                            "compress=zstd"
                            "noatime"
                          ];
                        };
                      };
                    };
                  };
                };
              };
            };
          };
        };
      };
    };
}
