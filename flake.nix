{
  description = "hxrts.com";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        tex = pkgs.texliveSmall.withPackages (ps: [ ps.needspace ]);
      in
      {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "hxrts-com";
          version = "0.1.0";
          src = ./.;
          nativeBuildInputs = [ pkgs.zola tex pkgs.just ];
          buildPhase = ''
            just cv
            zola build --output-dir public
          '';
          installPhase = "cp -r public $out";
        };

        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.zola
            tex
            pkgs.watchexec
            pkgs.just
            pkgs.git
          ];
        };
      }
    );
}
