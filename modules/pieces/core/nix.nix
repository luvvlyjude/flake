{ inputs, ... }:
{
  flake.nixosModules.nix = { lib, ... }: {
    imports = [
      inputs.nixpkgs.nixosModules.readOnlyPkgs
    ];

    nix = {
      gc = {
        automatic = true;
        dates = "weekly";
        options = "-d";
      };

      settings = {
        experimental-features = [
          "flakes"
          "nix-command"
        ];
        auto-optimise-store = true;
        commit-lock-file-summary = "flake(build): update inputs";

        # a flake's nixConfig would otherwise prompt mid-build to add caches
        accept-flake-config = false;

        # on 12/27/2026 at nixpkgs 23bf328 these caches scored (misses trickle down):
        # cache:                    hits:   rate:
        # cache.nixos.org           1945    82.0%
        # cache.numtide.com         37      1.6%
        # nix-community.cachix.org  21      0.9%
        # cache.nixos-cuda.org      18      0.8%
        #
        # total hits:               2021    85.2%
        # total misses:             351     14.8%
        # total requests:           2372    100.0%
        #
        # imap index from 1 and append priority string so order applies priority order
        substituters = lib.mkForce (
          lib.imap (i: url: "${url}?priority=${toString i}") [
            # official nixpkgs cache (included by default but i set it manually here with mkForce):
            # response times: (1st) ~14ms
            # parallel speed: (2nd) ~179 MB/s nar, 47 MB/s wire
            # overall cache hits: (1st) 82.0% 1945/2372
            # paths no other cache has: 75
            "https://cache.nixos.org"

            # numtide cache (for llm-agents input):
            # response times: (2nd) ~20ms
            # parallel speed: (1st) ~190 MB/s nar, 66 MB/s wire
            # overall cache hits: (2nd) 78.0% 1850/2372
            # paths no other cache has: 18
            "https://cache.numtide.com"

            # nix-community cache:
            # response times: (3rd) ~112ms
            # parallel speed: (3rd) ~97 MB/s nar, 43 MB/s wire
            # overall cache hits: (4th) 2.3% 54/2372
            # paths no other cache has: 15
            "https://nix-community.cachix.org"

            # nixos-cuda cache (because i have nixpkgs.config.cudaSupport enabled)
            # response times: (4th) ~196ms
            # parallel speed: (4th) ~8 MB/s nar, 8 MB/s wire
            # overall cache hits: (3rd) 75.0% 1778/2372
            # paths no other cache has: 18
            "https://cache.nixos-cuda.org"
          ]
        );
        trusted-public-keys = lib.mkForce [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];
      };
    };
  };
}
