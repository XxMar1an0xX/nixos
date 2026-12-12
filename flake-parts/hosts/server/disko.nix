{
  self,
  inputs,
  ...
}: {
  flake.diskoConfigurations.server = {...}: {
    imports = [inputs.disko.nixosModules.disko];
    disko.devices.disk.main = {
      type = "disk";
      #NOTE: esto es MUY sensitivo a cualquier cambio en el disco, cambiar con cuidado
      device = "/dev/disk/by-uuid/4a521f1d-939f-4d5d-8b3c-77ec9af0e1d6";

      content = {
        type = "gpt";

        partitions = {
          ESP = {
            size = "512MiB";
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
  };
}
