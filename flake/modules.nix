{ inputs, ... }: {
  imports = [
    inputs.flake-parts.flakeModules.modules

    ../modules/config.nix

    ../modules/hardware/intel.nix
    ../modules/hardware/firmware.nix
    ../modules/hardware/nvidia.nix
    ../modules/hardware/corsair.nix

    ../modules/system/swap.nix

    ../modules/networking/dns.nix
    ../modules/networking/time.nix
    ../modules/networking/network.nix
    ../modules/networking/mullvad.nix

    ../modules/audio/pipewire.nix

    ../modules/desktop/uwsm.nix
    ../modules/desktop/greetd.nix
    ../modules/desktop/cursor.nix
    ../modules/desktop/hyprland.nix
    ../modules/desktop/noctalia.nix

    ../modules/terminal/console.nix
    ../modules/terminal/foot.nix
    ../modules/terminal/zsh.nix
    ../modules/terminal/starship.nix
    ../modules/terminal/atuin.nix
  ];
}
