{
  description = "OPERATION FORGE reference application and packaging qualification environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      version = builtins.replaceStrings [ "\n" "\r" " " ] [ "" "" "" ] (builtins.readFile ./VERSION);
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.stdenvNoCC.mkDerivation {
            pname = "forge-ref";
            inherit version;
            src = self;
            dontBuild = true;
            installPhase = ''
              runHook preInstall
              # DESTDIR is the Nix output; PREFIX must stay empty so files land in $out/bin.
              make install DESTDIR=$out PREFIX=
              # Relocate the interpreter path for the Nix store binary.
              substituteInPlace $out/bin/forge-ref --replace-fail '#!/usr/bin/python3' '#!${pkgs.python3}/bin/python3'
              wrapProgram $out/bin/forge-ref \
                --prefix PYTHONPATH : $out/share/forge-ref/lib \
                --set FORGE_REF_CONFIG $out/etc/forge-ref/config.ini \
                --set FORGE_REF_ROOT $out/share/forge-ref
              runHook postInstall
            '';
            nativeBuildInputs = [ pkgs.makeWrapper ];
            meta = {
              description = "FORGE reference application for Linux packaging qualification";
              license = pkgs.lib.licenses.asl20;
              platforms = pkgs.lib.platforms.linux;
              mainProgram = "forge-ref";
            };
          };
        });

      checks = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          pkg = self.packages.${system}.default;
        in
        {
          package = pkg;
          unit = pkgs.stdenvNoCC.mkDerivation {
            pname = "forge-ref-unit";
            inherit version;
            src = self;
            nativeBuildInputs = [ pkgs.python3 ];
            buildPhase = ''
              export FORGE_REF_ALLOW_SOURCE=1
              export FORGE_REF_CONFIG=$PWD/config/config.ini
              export FORGE_REF_ROOT=$PWD
              export PYTHONPATH=$PWD/src
              python3 tests/unit/run_unit_tests.py
              python3 src/bin/forge-ref --config config/config.ini health
            '';
            installPhase = "mkdir -p $out; echo ok > $out/result";
          };
        });

      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.python3
              pkgs.gnumake
              pkgs.rpm
              pkgs.dpkg
              pkgs.createrepo_c
              pkgs.gnupg
              pkgs.git
            ];
          };
        });
    };
}
