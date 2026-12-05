{ lib, ... }: {
  flake.modules = {
    generic.pipewire = {
      options.noodle.audio = {
        useRealtimeKit = lib.mkEnableOption ''
          Enable RealtimeKit for audio services and daemons
        '';

        pipewire.enable = lib.mkEnableOption ''
          Enable PipeWire audio service alongside PulseAudio emulation
        '';
      };
    };

    nixos.pipewire =
      { config, ... }:
      let
        cfg = config.noodle.audio;
      in
      {
        config = lib.mkMerge [
          (lib.mkIf cfg.useRealtimeKit {
            security.rtkit.enable = true;
          })

          (lib.mkIf cfg.pipewire.enable {
            services.pipewire = {
              enable = true;
              pulse.enable = true;
            };
          })
        ];
      };
  };
}
