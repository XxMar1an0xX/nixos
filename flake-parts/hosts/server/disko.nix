{
  self,
  inputs,
  ...
}: {
  flake.diskoConfigurations.server = {...}: {
    imports = [inputs.disko.nixosModules.disko];
    disko.devices.disk = {
      main = {
        type = "disk";
        #NOTE: esto es MUY sensitivo a cualquier cambio en el disco, cambiar con cuidado
        # device = "/dev/disk/by-id/ata-ST500LT012-1DG142_WBYAEX1H";
        device = "/dev/disk/by-id/ata-SAMSUNG_MZ7LN256HAJQ-000L7_S3S7NX0M716360";

        content = {
          type = "gpt";

          partitions = {
            ESP = {
              size = "256M";
              type = "EF00";
              priority = 1;
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "fmask=0077"
                  "dmask=0077"
                ];
              };
            };

            root = {
              size = "100%";
              priority = 2;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
      jellyfin = {
        type = "disk";
        #NOTE: esto es MUY sensitivo a cualquier cambio en el disco, cambiar con cuidado
        device = "/dev/disk/by-id/ata-WDC_WD10EZEX-60WN4A0_WD-WCC6Y1JJ6C75";

        content = {
          type = "gpt";

          partitions = {
            root = {
              size = "100%";
              priority = 2;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/var/lib/nixos-containers/jellyfin/data/media";
              };
            };
          };
        };
      };
    };
  };
}
