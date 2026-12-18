{ inputs, config, ... }: {
  flake.nixosConfigurations =
    let
      importModules =
        classes:
        classes |> builtins.concatMap (class: config.flake.modules.${class} |> builtins.attrValues);

      # (config.flake.modules.generic |> builtins.attrValues)
      # ++ (config.flake.modules.{c;ass} |> builtins.attrValues);
    in
    {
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

              sharedModules = importModules [ "generic" ];

              users = {
                svc = ../users/svc;
                user = {
                  imports = [
                    ../users/user
                  ]
                  ++ importModules [ "homeManager" ];
                };
              };
            };
          }
        ]
        ++ (importModules [
          "generic"
          "nixos"
        ]);

        specialArgs = { inherit inputs; };
      };
    };
}
