{
  description = "Media server NixOS module";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
      ...
    }:
    let
      # NixOS module only works on Linux
      linuxSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      # Dev shell works on all systems
      allSystems = linuxSystems ++ [
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forLinux = nixpkgs.lib.genAttrs linuxSystems;
      forAll = nixpkgs.lib.genAttrs allSystems;
    in
    {
      # NixOS module - import this in your configuration
      nixosModules.media-server = import ./modules/nixos;
      nixosModules.default = self.nixosModules.media-server;

      # Dev shell for working on this module (all systems including macOS)
      devShells = forAll (
        system:
        import ./devshell.nix { pkgs = nixpkgs.legacyPackages.${system}; }
      );

      # Formatter (all systems)
      formatter = forAll (
        system:
        (treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} ./treefmt.nix).config.build.wrapper
      );

      # Checks (Linux only - module evaluation needs NixOS)
      checks = forLinux (system: {
        formatting =
          (treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} ./treefmt.nix).config.build.check
            self;
      });
    };
}
