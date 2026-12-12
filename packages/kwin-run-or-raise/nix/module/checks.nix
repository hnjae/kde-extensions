# SPDX-FileCopyrightText: 2026 KIM Hyunjae
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  perSystem =
    { config, pkgs, ... }:
    let
      package = config.packages.kwin-run-or-raise;
    in
    {
      checks.kwin-run-or-raise-check = pkgs.stdenvNoCC.mkDerivation {
        pname = "kwin-run-or-raise-check";
        inherit (package) version;
        src = package.checkSource;

        nativeBuildInputs = [
          pkgs.biome
          pkgs.kdePackages.kpackage
          pkgs.kdePackages.kwin
          pkgs.nodejs
          pkgs.typescript_7
        ];

        dontConfigure = true;
        dontWrapQtApps = true;

        buildPhase = ''
          runHook preBuild

          cd packages/kwin-run-or-raise

          tsc --project tsconfig.json
          node scripts/build-package.mjs
          tsc --project tests/tsconfig.json

          runHook postBuild
        '';

        doCheck = true;

        checkPhase = ''
          runHook preCheck

          tsc --noEmit --project tsconfig.json
          tsc --noEmit --project tests/tsconfig.json
          (cd ../.. && biome ci --config-path biome.json packages/kwin-run-or-raise/package.json packages/kwin-run-or-raise/scripts packages/kwin-run-or-raise/src packages/kwin-run-or-raise/tests packages/kwin-run-or-raise/tsconfig.json)
          node scripts/check-kpackage.mjs
          node --test build-tests/*.test.js

          runHook postCheck
        '';

        installPhase = ''
          runHook preInstall

          packageRoot="${package}/share/kwin/scripts/${package.pluginId}"
          test -f "$packageRoot/metadata.json"
          test -f "$packageRoot/contents/code/main.js"
          test -x "${package}/libexec/kwin-run-or-raise-launcher"
          grep -q "Exec=${package}/libexec/kwin-run-or-raise-launcher" \
            "${package}/share/dbus-1/services/org.hnjae.KwinRunOrRaise.Launcher.service"

          touch "$out"
          runHook postInstall
        '';
      };
    };
}
