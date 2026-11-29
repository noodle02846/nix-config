{ inputs, config, ... }: {
  flake.nixosConfigurations = {
    desktop = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        ../hosts/desktop
        inputs.sops.nixosModules.sops
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };

            sharedModules =
              (config.flake.modules.generic |> builtins.attrValues)
              ++ (config.flake.modules.homeManager |> builtins.attrValues);

            users = {
              svc = ../users/svc;
              user = ../users/user;
            };
          };
        }
      ]
      ++ (
        (config.flake.modules.generic |> builtins.attrValues)
        ++ (config.flake.modules.nixos |> builtins.attrValues)
      );

      specialArgs = { inherit inputs; };
    };
  };
}
