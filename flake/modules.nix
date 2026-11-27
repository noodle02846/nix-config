{ inputs, ... }: {
  imports = [
    inputs.flake-parts.flakeModules.modules

    ../modules/hardware/nvidia.nix
    ../modules/hardware/corsair.nix
  ];
}
