# Numbered Task Manager Activation

- `Meta+1` through `Meta+9` activate the task in the matching numbered slot.
- `Meta+0` activates the final item in the visible item order. It is based on item order, not on a numbered slot or on pixel clipping, and it does nothing when there is no visible item.
- Numbered Task Manager registers the global shortcut actions `Activate Numbered Task Manager Entry 1` through `Activate Numbered Task Manager Entry 10` under the `Numbered Task Manager` shortcut component.
- `Meta+1` through `Meta+9` are assigned to entries `1` through `9` by default.
- Entry `10` has no default shortcut because Plasma assigns `Meta+0` to `Zoom to Actual Size`. The user must assign `Meta+0` to `Activate Numbered Task Manager Entry 10` in the system shortcut settings.
- If the `Meta+0` target is also one of slots `1` through `9`, both shortcuts activate the same item.
- When KDE's built-in task manager applet is also present, both components assign `Meta+1` through `Meta+9`, and only the component registered first responds. Unassign the other component's entries to remove the ambiguity.
- `Meta+0` is intentionally unbadged. Users identify its target by the final item position, not by a number label.
- Activating a launcher starts the application.
- Activating a window focuses and raises that window, restoring it if minimized.
- `Meta+1` through `Meta+9` targets are based on visible task slots, not on the most recently opened or most recently active application.
