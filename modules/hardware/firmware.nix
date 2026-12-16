{ lib, ... }: {
  flake.modules = {
    generic.firmware = {
      options.noodle.hardware.firmware.enableRedistribution =
        lib.mkEnableOption "redistributable firmware";
    };

    nixos.firmware =
      { config, ... }:
      let
        cfg = config.noodle.hardware.firmware;
      in
      {
        config = lib.mkIf cfg.enableRedistribution {
          hardware.enableRedistributableFirmware = true;
        };
      };
  };
}
