{ lib, ... }: {
  flake.modules = {
    generic.intel = {
      options.noodle.hardware.intel.updateMicrocode = lib.mkEnableOption ''
        microcode updates
      '';
    };

    nixos.intel =
      { config, ... }:
      let
        cfg = config.noodle.hardware.intel;
      in
      {
        config = lib.mkIf cfg.updateMicrocode {
          hardware.cpu.intel.updateMicrocode = true;
        };
      };
  };
}
