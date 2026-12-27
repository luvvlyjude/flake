{
  x86_64-linux = {
    buildSystem = "x86_64-linux";
    nixpkgs = "nixpkgs";
    config.cudaSupport = true;
  };

  armv7l-linux = {
    buildSystem = "x86_64-linux";
    nixpkgs = "nixpkgs-stable";
    config = { };
  };
}
