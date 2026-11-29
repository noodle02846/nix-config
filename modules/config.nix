_: {
  flake.modules.homeManager.config = { osConfig, ... }: {
    _module.args.noodle = osConfig.noodle;
  };
}
