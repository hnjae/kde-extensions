# SPDX-License-Identifier: AGPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 KIM Hyunjae

{
  description = "A collection of Plasma extensions.";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0"; # Most recently published stable
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
      ];

      imports = [
        ./nix/modules/devshell.nix
        ./packages/kwin-ime-refocus/flake-module.nix
        ./packages/kwin-run-or-raise/flake-module.nix
        ./packages/numbered-task-manager/flake-module.nix
        ./packages/tab-pager/flake-module.nix
      ];
    };
}
