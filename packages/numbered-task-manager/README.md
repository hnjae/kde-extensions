# Numbered Task Manager

A Plasma 6 task manager plasmoid for keyboard-friendly window selection.

Numbered Task Manager is an icons-and-text task manager that keeps the visible
task order aligned with `Meta+1` through `Meta+9`. The first nine normal tasks
show number badges, later tasks remain visible without badges, and `Meta+0`
activates the final visible item.

The widget registers its own shortcuts, under the `Numbered Task Manager` component in the system shortcut settings. `Meta+1` through `Meta+9` are bound by default. `Meta+0` is not bound because Plasma uses it for `Zoom to Actual Size`; assign it to `Activate Numbered Task Manager Entry 10` yourself. When KDE's built-in task manager applet is also on a panel, remove its `Meta+1` through `Meta+9` bindings, because only one component can respond to a key press.

## Implemented v1 behavior

- Current-virtual-desktop task list using KDE Plasma's `org.kde.taskmanager`
  model.
- Per-window task items with grouping disabled and screen filtering disabled.
- Pinned launcher persistence, pin/unpin context actions, launch-in-place, and
  drag reordering within the pinned or unpinned area.
- Cross-boundary drops between pinned and unpinned tasks are ignored.
- A far-right remote-attention item for demanding-attention windows on another
  virtual desktop. It stays outside the numbered task order and becomes the
  `Meta+0` target while visible.

## Requirements

- KDE Plasma 6.6 or newer.
- Qt 6 and KDE Frameworks 6 runtime packages from the target distribution.

Numbered Task Manager includes a native QML plugin. A loose `.plasmoid` archive is not a supported installation artifact because Plasma's applet installer does not install the compiled plugin into the target system's Qt 6 QML import path.

## Install

### NixOS

Use the flake package in your system configuration so the applet and native QML module are installed together:

```nix
environment.systemPackages = [
  inputs.kde-plasma-extensions.packages.${pkgs.stdenv.hostPlatform.system}.numbered-task-manager
];
```

Then rebuild the system and restart Plasma Shell or log out and back in before adding the widget.

Downstream packages should use the complete CMake install tree rather than packaging only the applet directory.

## Development

`just build` produces the coherent Nix system package containing both the applet and native QML module.

```sh
just test
just test-qml
just lint-qml
just check
just build
```

Manual Plasma verification is still required for shortcut delivery,
launch-in-place behavior, drag/drop ordering, and remote-attention activation.
