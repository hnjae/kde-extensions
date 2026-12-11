# SPDX-FileCopyrightText: 2026 KIM Hyunjae
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  perSystem =
    { config, pkgs, ... }:
    let
      package = config.packages.kwin-ime-refocus;
    in
    {
      checks.kwin-ime-refocus-check = pkgs.stdenvNoCC.mkDerivation {
        pname = "kwin-ime-refocus-check";
        inherit (package) version;
        src = package.checkSource;

        nativeBuildInputs = [
          pkgs.biome
          pkgs.kdePackages.kpackage
          pkgs.kdePackages.kwin
          pkgs.nodejs
          pkgs.typescript_5
        ];

        dontConfigure = true;
        dontWrapQtApps = true;

        buildPhase = ''
          runHook preBuild

          cd packages/kwin-ime-refocus

          tsc --project tsconfig.json --outFile build/src/main.js
          node scripts/build-package.mjs
          tsc --project tests/tsconfig.json

          runHook postBuild
        '';

        doCheck = true;

        checkPhase = ''
          runHook preCheck

          tsc --noEmit --project tsconfig.json
          tsc --noEmit --project tests/tsconfig.json
          (cd ../.. && biome ci --config-path biome.json packages/kwin-ime-refocus/kpackage.json packages/kwin-ime-refocus/package.json packages/kwin-ime-refocus/scripts packages/kwin-ime-refocus/src packages/kwin-ime-refocus/tests packages/kwin-ime-refocus/tsconfig.json)
          node scripts/check-kpackage.mjs
          node --test build-tests/*.test.js

          runHook postCheck
        '';

        installPhase = ''
          runHook preInstall

          packageRoot="${package}/share/kwin/scripts/${package.pluginId}"
          test -f "$packageRoot/metadata.json"
          test -f "$packageRoot/contents/${package.mainScriptRelativePath}"

          touch "$out"
          runHook postInstall
        '';
      };
    };
}
