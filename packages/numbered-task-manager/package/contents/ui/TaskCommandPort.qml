// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick as QtQuick

QtQuick.QtObject {
    id: root

    property var taskModel

    function modelIndex(sourceIndex) {
        return taskModel.makePersistentModelIndex(sourceIndex);
    }

    function supportsContextMenuTaskRequest(requestMethod) {
        switch (requestMethod) {
        case "requestNewInstance":
        case "requestMove":
        case "requestResize":
        case "requestToggleMinimized":
        case "requestToggleMaximized":
        case "requestToggleKeepAbove":
        case "requestToggleKeepBelow":
        case "requestToggleFullScreen":
        case "requestToggleShaded":
        case "requestToggleNoBorder":
        case "requestToggleExcludeFromCapture":
        case "requestClose":
        case "requestActivities":
        case "requestVirtualDesktops":
        case "requestNewVirtualDesktop":
            return typeof taskModel[requestMethod] === "function";
        default:
            return false;
        }
    }

    function requestNewInstance(sourceIndex) {
        taskModel.requestNewInstance(modelIndex(sourceIndex));
    }

    function requestMove(sourceIndex) {
        taskModel.requestMove(modelIndex(sourceIndex));
    }

    function requestResize(sourceIndex) {
        taskModel.requestResize(modelIndex(sourceIndex));
    }

    function requestToggleMinimized(sourceIndex) {
        taskModel.requestToggleMinimized(modelIndex(sourceIndex));
    }

    function requestToggleMaximized(sourceIndex) {
        taskModel.requestToggleMaximized(modelIndex(sourceIndex));
    }

    function requestToggleKeepAbove(sourceIndex) {
        taskModel.requestToggleKeepAbove(modelIndex(sourceIndex));
    }

    function requestToggleKeepBelow(sourceIndex) {
        taskModel.requestToggleKeepBelow(modelIndex(sourceIndex));
    }

    function requestToggleFullScreen(sourceIndex) {
        taskModel.requestToggleFullScreen(modelIndex(sourceIndex));
    }

    function requestToggleShaded(sourceIndex) {
        taskModel.requestToggleShaded(modelIndex(sourceIndex));
    }

    function requestToggleNoBorder(sourceIndex) {
        taskModel.requestToggleNoBorder(modelIndex(sourceIndex));
    }

    function requestToggleExcludeFromCapture(sourceIndex) {
        taskModel.requestToggleExcludeFromCapture(modelIndex(sourceIndex));
    }

    function requestClose(sourceIndex) {
        taskModel.requestClose(modelIndex(sourceIndex));
    }

    function requestActivities(sourceIndex, activities) {
        taskModel.requestActivities(modelIndex(sourceIndex), activities);
    }

    function requestVirtualDesktops(sourceIndex, virtualDesktops) {
        taskModel.requestVirtualDesktops(modelIndex(sourceIndex), virtualDesktops);
    }

    function requestNewVirtualDesktop(sourceIndex) {
        taskModel.requestNewVirtualDesktop(modelIndex(sourceIndex));
    }
}
