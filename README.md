# KDE Plasma Extensions

<div align="center">

*A collection of KWin scripts and Plasma widgets for KDE Plasma 6, built and packaged with Nix*

[![KDE](https://img.shields.io/badge/KDE-1D99F3?logo=kde&logoColor=white)](https://kde.org/)
[![Nix Flakes](https://img.shields.io/badge/Nix-flakes-5277C3?style=flat-square&logo=nixos&logoColor=white)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/License-AGPL--3.0--or--later-blue?style=flat-square)](LICENSE)

[Extensions](#extensions) • [Installation](#installation) • [Development](#development)

</div>

A monorepo of small, focused Plasma 6 extensions: two KWin scripts that improve window and keyboard handling, and two Plasma widgets that add panel-native desktop switching and keyboard-friendly task management. Every extension is reproducibly built and tested through a single Nix flake.

> [!WARNING]
> Everything in the project is vibe-coded. No quality or maintainability is guaranteed.

## Extensions

| Extension                                               | Type          | Description                                                              |
| ------------------------------------------------------- | ------------- | ------------------------------------------------------------------------ |
| [Tab Pager](packages/tab-pager)                         | Plasma widget | Compact virtual desktop switcher: click or scroll to change desktops     |
| [Numbered Task Manager](packages/numbered-task-manager) | Plasma widget | Task manager whose order matches `Meta+1` through `Meta+9` number badges |
| [KWin Run or Raise](packages/kwin-run-or-raise)         | KWin script   | Shortcuts that raise, cycle, restore, or launch applications             |
| [KWin IME Refocus](packages/kwin-ime-refocus)           | KWin script   | On-demand focus toggle to recover IME input on Wayland                   |

Each package directory contains its own README with full behavior, configuration, and usage documentation, plus `docs/spec/` describing the intended user-visible behavior.

## Requirements

- KDE Plasma 6.5 or newer (6.6 or newer for Numbered Task Manager)
- Qt 6 and KDE Frameworks 6 runtime packages from the target distribution
- Nix with [flakes enabled](https://nixos.wiki/wiki/Flakes) for building (x86_64-linux)

Both widgets include a native QML plugin, so a loose `.plasmoid` archive is not a supported installation artifact: the compiled plugin must be installed into the system Qt 6 QML import path. The Nix packages handle this.

## Installation

### NixOS

Add the flake to your inputs, then install the packages you want:

```nix
{
  inputs.kde-plasma-extensions.url = "github:hnjae/kde-plasma-extensions";

  # In your configuration:
  environment.systemPackages = [
    inputs.kde-plasma-extensions.packages.${pkgs.stdenv.hostPlatform.system}.tab-pager
    inputs.kde-plasma-extensions.packages.${pkgs.stdenv.hostPlatform.system}.numbered-task-manager
    inputs.kde-plasma-extensions.packages.${pkgs.stdenv.hostPlatform.system}.kwin-run-or-raise
    inputs.kde-plasma-extensions.packages.${pkgs.stdenv.hostPlatform.system}.kwin-ime-refocus
  ];
}
```

Then rebuild your system and restart Plasma Shell or log out and back in.

### From source

KWin scripts can be built from a package directory. The build runs in the repository's development shell:

```sh
nix develop 'github:hnjae/kde-plasma-extensions' -c just build-kpackage
kpackagetool6 --type=KWin/Script --install dist/kwin-run-or-raise-0.1.0.kwinscript
```

For the widgets, see the package READMEs — [Tab Pager](packages/tab-pager) and [Numbered Task Manager](packages/numbered-task-manager) — for build details.

## Development

Enter the development shell, which exposes all formatting and build tools:

```sh
nix develop
```

Common commands from the repository root:

| Command             | Description                                     |
| ------------------- | ----------------------------------------------- |
| `just format`       | Format the tree with treefmt                    |
| `just pre-commit`   | Run pre-commit hooks on all files               |
| `just ci`           | Run all checks, equivalent to `nix flake check` |
| `just flake-show`   | Show flake outputs                              |
| `just flake-update` | Update flake lock files                         |

Each package has its own justfile with `build`, `test`, `lint`, and `check` recipes. Run them from the package directory:

```sh
cd packages/tab-pager
just build
just test
```

### Repository layout

- `packages/` — one directory per extension, self-contained with sources, tests, Nix packaging, and specs
- `nix/` — shared flake modules and the dev-partition flake
