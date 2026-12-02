{
  # for discord tts i guess
  # services.speechd.enable = true;

  flake.homeModules.discord = { config, pkgs, ... }: {
    programs.discord = {
      enable = true;

      package =
        let
          discord = pkgs.discord.override {
            enableAutoscroll = true;
            withTTS = false;
          };
        in
        discord.override {
          # 1.0.171 dropped the legacy module updater; drop once nixpkgs#596428 reaches the pin
          unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
            postInstall = (old.postInstall or "") + ''
              sed -i "1a \"disableUpdater\": true, \"localModulesRoot\": \"$out/opt/Discord/modules\"," \
                $out/opt/Discord/resources/build_info.json
            '';
          });
        };
    };

    # discord rewrites this at runtime and hm bitches when it's in the way
    home.file."${config.xdg.configHome}/discord/settings.json".force = true;
  };
}
