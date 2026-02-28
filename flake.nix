{
  description = "Sefirah website";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = {nixpkgs, ...}: let
    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];

    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);

    packages = forAllSystems (system: {
      default = nixpkgs.legacyPackages.${system}.stdenv.mkDerivation {
        pname = "Ouroboros";
        version = "0.0.1";

        src = builtins.path {
          path = ./.;
          name = "my-website-src";
          filter = path: type:
            builtins.elem (baseNameOf (toString path)) [
              "index.html"
              "ouroboros.ico"
              "ouroboros.png"
              "robots.txt"
              "style.css"
            ];
        };

        dontBuild = true;

        installPhase = ''
          mkdir -p $out
          cp -r * $out/
        '';
      };
    });
  };
}
