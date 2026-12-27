{
  flake.homeModules.lsp =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      inherit (lib)
        genAttrs
        getExe
        getExe'
        mapAttrs
        optionalAttrs
        ;

      toLang = lang: exts: genAttrs exts (_: lang);

      # nixd option completion for NixOS and home-manager options
      flakeOptions = "(builtins.getFlake \"${osConfig.programs.nh.flake}\").nixosConfigurations.${osConfig.networking.hostName}.options";

      servers = {
        bash-language-server = {
          command = getExe pkgs.bash-language-server;
          args = [ "start" ];
          extensionToLanguage = toLang "shellscript" [
            ".bash"
            ".sh"
          ];
        };

        clangd = {
          command = getExe' pkgs.clang-tools "clangd";
          extensionToLanguage =
            toLang "c" [
              ".c"
              ".h"
            ]
            // toLang "cpp" [
              ".cc"
              ".cpp"
              ".hpp"
            ];
        };

        lua-language-server = {
          command = getExe pkgs.lua-language-server;
          extensionToLanguage.".lua" = "lua";
        };

        nixd = {
          command = getExe pkgs.nixd;
          extensionToLanguage.".nix" = "nix";
          settings = {
            nixpkgs.expr = "import <nixpkgs> {}";
            formatting.command = [ (getExe pkgs.nixfmt) ];
            options = {
              nixos.expr = flakeOptions;
              home-manager.expr = "${flakeOptions}.home-manager.users.type.getSubOptions []";
            };
          };
        };

        ruff = {
          command = getExe pkgs.ruff;
          args = [ "server" ];
          extensionToLanguage.".py" = "python";
        };

        rust-analyzer = {
          command = getExe pkgs.rust-analyzer;
          extensionToLanguage.".rs" = "rust";
        };

        ty = {
          command = getExe pkgs.ty;
          args = [ "server" ];
          extensionToLanguage.".py" = "python";
        };
      };
    in
    {
      programs.claude-code.lspServers = mapAttrs (_: server: removeAttrs server [ "settings" ]) servers;

      programs.zed-editor.userSettings.lsp = mapAttrs (
        _: server:
        {
          binary = {
            path = server.command;
            arguments = server.args or [ ];
          };
        }
        // optionalAttrs (server ? settings) { inherit (server) settings; }
      ) servers;

      home.packages = [
        pkgs.cargo
        pkgs.clippy
        pkgs.gcc
        pkgs.rustc
        pkgs.rustfmt
      ];
    };
}
