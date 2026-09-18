// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick as QtQuick
import org.hnjae.numberedtaskmanager as NumberedTaskManager
import "TaskContextMenuRequestLogic.mjs" as TaskContextMenuRequestLogic

QtQuick.Item {
    id: root

    property var launcherReadPort
    property QtQuick.Component menuComponent: contextMenuComponent
    property var taskCommandPort
    property var taskRolePort
    readonly property NumberedTaskManager.TaskContextMenuBackend desktopActionBackend: NumberedTaskManager.TaskContextMenuBackend {
        onDesktopActionResult: result => {
            root.actionResult(result);
        }
    }

    signal actionResult(var result)
    signal launcherCommandRequested(var command)

    height: 0
    visible: false
    width: 0

    function contextMenuRequest(request) {
        return Object.assign({
            taskRolePort: root.taskRolePort
        }, request || ({}));
    }

    function notifyContextMenuOpened(menuRequest) {
        if (typeof menuRequest.onContextMenuOpened === "function") {
            menuRequest.onContextMenuOpened();
        }
    }

    function notifyContextMenuClosed(menuRequest) {
        if (typeof menuRequest.onContextMenuClosed === "function") {
            menuRequest.onContextMenuClosed();
        }
    }

    function openTaskContextMenu(request) {
        const menuRequest = TaskContextMenuRequestLogic.contextMenuRequestResult(contextMenuRequest(request));
        if (!menuRequest.ok) {
            actionResult(menuRequest);
            return;
        }

        const visualParent = menuRequest.visualParent;
        const menu = root.menuComponent.createObject(visualParent, {
            desktopActionBackend: root.desktopActionBackend,
            launcherReadPort: root.launcherReadPort,
            sourceIndex: menuRequest.sourceIndex,
            task: menuRequest.task || {},
            taskCommandPort: root.taskCommandPort,
            taskRolePort: menuRequest.taskRolePort,
            visualParent: visualParent,
            visualParentWidth: menuRequest.visualParentWidth
        });
        const creationResult = TaskContextMenuRequestLogic.contextMenuCreationResult(menu, menuRequest);
        if (!creationResult.ok) {
            actionResult(creationResult);
            return;
        }

        notifyContextMenuOpened(menuRequest);
        // qmllint disable missing-property
        // The injectable component is required to implement the menu protocol checked by the executable boundary test.
        menu.closed.connect(() => root.notifyContextMenuClosed(menuRequest));

        menu.actionResult.connect(result => root.actionResult(result));
        menu.launcherCommandRequested.connect(command => root.launcherCommandRequested(command));
        menu.show();
        // qmllint enable missing-property
    }

    QtQuick.Component {
        id: contextMenuComponent

        TaskContextMenu {}
    }
}
