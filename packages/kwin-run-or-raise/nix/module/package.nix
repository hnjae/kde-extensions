# SPDX-FileCopyrightText: 2026 KIM Hyunjae
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages.kwin-run-or-raise =
        let
          pluginId = "org.hnjae.kwin-run-or-raise";
          version = "0.1.0";

          packageRoot = ../../.;
          repoRoot = ../../../..;
          source = lib.fileset.toSource {
            root = packageRoot;
            fileset = lib.fileset.unions [
              ../../launcher
              ../../scripts
              ../../src
              ../../tsconfig.json
            ];
          };
          checkSource = lib.fileset.toSource {
            root = repoRoot;
            fileset = lib.fileset.unions [
              ../../../../biome.json
              ../../../../.editorconfig
              ../../package.json
              ../../scripts
              ../../src
              ../../tests
              ../../tsconfig.json
            ];
          };
        in
        pkgs.stdenv.mkDerivation {
          pname = "kwin-run-or-raise";
          inherit version;
          src = source;

          nativeBuildInputs = [
            pkgs.cmake
            pkgs.kdePackages.extra-cmake-modules
            pkgs.ninja
            pkgs.nodejs
            pkgs.typescript_7
          ];

          buildInputs = [
            pkgs.kdePackages.kcoreaddons
            pkgs.kdePackages.kio
            pkgs.kdePackages.kservice
            pkgs.kdePackages.qtbase
          ];

          dontConfigure = true;
          dontWrapQtApps = true;

          buildPhase = ''
            runHook preBuild

            tsc --project tsconfig.json
            node scripts/build-package.mjs

            cmake -S launcher -B launcher-build -G Ninja
            cmake --build launcher-build

            runHook postBuild
          '';

          installPhase = ''
                        runHook preInstall

                        install -d "$out/share/kwin/scripts/${pluginId}"
                        cp -R dist/kwin-run-or-raise/. "$out/share/kwin/scripts/${pluginId}/"

                        cmake --install launcher-build --prefix "$out"

                        install -d "$out/share/dbus-1/services"
                        cat > "$out/share/dbus-1/services/org.hnjae.KwinRunOrRaise.Launcher.service" <<EOF
            [D-BUS Service]
            Name=org.hnjae.KwinRunOrRaise.Launcher
            Exec=$out/libexec/kwin-run-or-raise-launcher
            EOF

                        runHook postInstall
          '';

          passthru = {
            inherit
              checkSource
              pluginId
              source
              version
              ;
            kpackageCheckFiles = [
              "metadata.json"
              "contents/code/main.js"
              "contents/config/main.xml"
              "contents/ui/config.ui"
            ];
            kwinScriptInstallPath = "share/kwin/scripts/${pluginId}";
            mainScriptRelativePath = "code/main.js";
            packageName = "kwin-run-or-raise";
          };

          meta = {
            description = "A KWin script for run-or-raise global shortcuts";
            homepage = "https://github.com/hnjae/kde-plasma-extensions";
            license = lib.licenses.agpl3Plus;
            platforms = lib.platforms.linux;
          };
        };
    };
}
