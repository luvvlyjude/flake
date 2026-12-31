{
  description = "Jude's Flake :3";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    systems = {
      url = "path:./systems";
      flake = false;
    };

    crane.url = "github:ipetkov/crane";

    # for mcsr mods
    mcsr-meta = {
      url = "github:tildejustin/mcsr-meta/schema-7";
      flake = false;
    };
    mcsr-ranked = {
      url = "file+https://api.modrinth.com/v2/project/mcsr-ranked/version";
      flake = false;
    };

    # source only, for claude plugins (see ./modules/pieces/development/ai/claude)
    classifier-dev = {
      url = "github:mrmps/classifier-dev";
      flake = false;
    };
    humanizer = {
      url = "github:blader/humanizer";
      flake = false;
    };

    bcachefs-tools = {
      url = "github:koverstreet/bcachefs-tools/v1.40.2";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        crane.follows = "crane";
        rust-overlay.follows = "rust-overlay";
        treefmt-nix.follows = "treefmt-nix";
        flake-parts.follows = "flake-parts";
        # only used by its devshell
        charon.follows = "";
        # dont need these either
        flake-compat.follows = "";
        nix-github-actions.follows = "";
      };
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    import-tree.url = "github:denful/import-tree";

    jay = {
      url = "github:luvvlyjude/jay";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        crane.follows = "crane";
        rust-overlay.follows = "rust-overlay";
      };
    };

    jay-screenshot = {
      url = "github:Ktrompfl/jay-screenshot";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.jay.follows = "jay";
    };

    jay-tray-item = {
      url = "github:luvvlyjude/jay-tray-item";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      # omitting nixpkgs follows costs a second nixpkgs evaluation but guarantees binary cache hits
      inputs.flake-parts.follows = "flake-parts";
      inputs.systems.follows = "systems";
    };

    mcsr-nixos = {
      url = "github:luvvlyjude/mcsr-nixos/saves-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcraft = {
      url = "github:loystonpais/nixcraft";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        import-tree.follows = "import-tree";
      };
    };

    preservation.url = "github:nix-community/preservation";

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    waywall-config = {
      url = "git+https://github.com/luvvlyjude/waywall-config?submodules=1";
      flake = false;
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
