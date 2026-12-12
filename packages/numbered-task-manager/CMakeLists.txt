# SPDX-FileCopyrightText: 2026 KIM Hyunjae
# SPDX-License-Identifier: AGPL-3.0-or-later

cmake_minimum_required(VERSION 3.25)

project(numberedtaskmanager VERSION 0.1.0 LANGUAGES CXX)

set(QML_MODULE_URI "org.hnjae.numberedtaskmanager")
set(QML_MODULE_DIR "org/hnjae/numberedtaskmanager")
set(PLASMOID_ID "org.hnjae.numberedtaskmanager")
set(QML_BUILD_DIR "${CMAKE_BINARY_DIR}/qml")

find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(CTest)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick Test)
find_package(KF6 REQUIRED COMPONENTS Config GlobalAccel KIO Service)

set(CMAKE_AUTOMOC ON)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(numberedtaskmanagerplugin SHARED
    src/desktopactionjobowner.cpp
    src/desktopactionjobowner.h
    src/desktopactionlogic.cpp
    src/desktopactionlogic.h
    src/numberedtaskmanagerplugin.cpp
    src/numberedtaskmanagerplugin.h
    src/taskcontextmenubackend.cpp
    src/taskcontextmenubackend.h
    src/taskentryshortcutbackend.cpp
    src/taskentryshortcutbackend.h
    src/taskentryshortcutlogic.cpp
    src/taskentryshortcutlogic.h
)
set_target_properties(numberedtaskmanagerplugin PROPERTIES
    LIBRARY_OUTPUT_DIRECTORY "${QML_BUILD_DIR}/${QML_MODULE_DIR}"
)
configure_file(src/org/hnjae/numberedtaskmanager/qmldir "${QML_BUILD_DIR}/${QML_MODULE_DIR}/qmldir" COPYONLY)
configure_file(src/org/hnjae/numberedtaskmanager/numberedtaskmanagerplugin.qmltypes "${QML_BUILD_DIR}/${QML_MODULE_DIR}/numberedtaskmanagerplugin.qmltypes" COPYONLY)
target_compile_definitions(numberedtaskmanagerplugin PRIVATE
    NUMBEREDTASKMANAGER_QML_URI="${QML_MODULE_URI}"
)
target_link_libraries(numberedtaskmanagerplugin PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    KF6::ConfigCore
    KF6::GlobalAccel
    KF6::KIOGui
    KF6::Service
)

if(BUILD_TESTING)
    find_program(QMLTESTRUNNER_EXECUTABLE qmltestrunner REQUIRED)

    add_executable(desktopactionlogic_test
        src/desktopactionjobowner.cpp
        src/desktopactionjobowner.h
        src/desktopactionlogic.cpp
        src/desktopactionlogic.h
        tests/desktopactionlogic_test.cpp
    )
    target_link_libraries(desktopactionlogic_test PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Test
        KF6::KIOGui
        KF6::Service
    )
    add_test(NAME desktopactionlogic_test COMMAND desktopactionlogic_test)
    set_tests_properties(desktopactionlogic_test PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
    )

    add_executable(taskentryshortcutlogic_test
        src/taskentryshortcutlogic.cpp
        src/taskentryshortcutlogic.h
        tests/taskentryshortcutlogic_test.cpp
    )
    target_link_libraries(taskentryshortcutlogic_test PRIVATE
        Qt6::Gui
        Qt6::Test
    )
    add_test(NAME taskentryshortcutlogic_test COMMAND taskentryshortcutlogic_test)

    add_library(numberedtaskmanagertestplugin SHARED
        tests/qml/testtaskmodel.cpp
        tests/qml/testtaskmodel.h
        tests/qml/testtypesplugin.cpp
        tests/qml/testtypesplugin.h
    )
    set(TEST_QML_MODULE_DIR "org/hnjae/numberedtaskmanager/testing")
    set_target_properties(numberedtaskmanagertestplugin PROPERTIES
        LIBRARY_OUTPUT_DIRECTORY "${QML_BUILD_DIR}/${TEST_QML_MODULE_DIR}"
    )
    target_link_libraries(numberedtaskmanagertestplugin PRIVATE Qt6::Core Qt6::Qml)
    configure_file(tests/qml/testing-qmldir "${QML_BUILD_DIR}/${TEST_QML_MODULE_DIR}/qmldir" COPYONLY)

    set(qml_test_import_arguments -import "${QML_BUILD_DIR}")
    foreach(import_path IN LISTS NUMBERED_TASK_MANAGER_QML_IMPORT_PATHS)
        list(APPEND qml_test_import_arguments -import "${import_path}")
    endforeach()
    add_test(NAME qml_component_tests
        COMMAND "${QMLTESTRUNNER_EXECUTABLE}"
            -input "${CMAKE_SOURCE_DIR}/tests/qml"
            ${qml_test_import_arguments}
    )
    set_tests_properties(qml_component_tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software"
        TIMEOUT 60
    )

    add_executable(qml_drag_integration_test tests/qml_host_integration_test.cpp)
    target_compile_definitions(qml_drag_integration_test PRIVATE
        NUMBERED_TASK_MANAGER_DRAG_FIXTURE="${CMAKE_SOURCE_DIR}/tests/qml/fixtures/DragIntegrationHarness.qml"
    )
    target_link_libraries(qml_drag_integration_test PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::Test
    )
    add_test(NAME qml_drag_integration_test COMMAND qml_drag_integration_test)
    string(REPLACE ";" ":" qml_test_import_path "${QML_BUILD_DIR};${NUMBERED_TASK_MANAGER_QML_IMPORT_PATHS}")
    set_tests_properties(qml_drag_integration_test PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software;QML2_IMPORT_PATH=${qml_test_import_path}"
        TIMEOUT 60
    )

    find_program(PLASMAWINDOWED_EXECUTABLE plasmawindowed REQUIRED)
    find_program(TIMEOUT_EXECUTABLE timeout REQUIRED)
    find_program(BASH_EXECUTABLE bash REQUIRED)
    find_program(DBUS_RUN_SESSION_EXECUTABLE dbus-run-session REQUIRED)
    add_test(NAME plasma_applet_smoke
        COMMAND "${BASH_EXECUTABLE}" "${CMAKE_SOURCE_DIR}/tests/plasma_applet_smoke.sh"
            "${TIMEOUT_EXECUTABLE}"
            "${DBUS_RUN_SESSION_EXECUTABLE}"
            "${NUMBERED_TASK_MANAGER_DBUS_SESSION_CONFIG}"
            "${PLASMAWINDOWED_EXECUTABLE}"
            "${CMAKE_SOURCE_DIR}/package"
    )
    set_tests_properties(plasma_applet_smoke PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software;QML2_IMPORT_PATH=${qml_test_import_path}"
        TIMEOUT 10
    )
endif()

install(TARGETS numberedtaskmanagerplugin
    LIBRARY DESTINATION "${KDE_INSTALL_QMLDIR}/${QML_MODULE_DIR}"
)
install(FILES
    src/org/hnjae/numberedtaskmanager/qmldir
    src/org/hnjae/numberedtaskmanager/numberedtaskmanagerplugin.qmltypes
    DESTINATION "${KDE_INSTALL_QMLDIR}/${QML_MODULE_DIR}"
)
install(DIRECTORY package/
    DESTINATION "${KDE_INSTALL_DATADIR}/plasma/plasmoids/${PLASMOID_ID}"
)
install(FILES metainfo/${PLASMOID_ID}.metainfo.xml
    DESTINATION "${KDE_INSTALL_DATADIR}/metainfo"
)
install(DIRECTORY LICENSES/
    DESTINATION "${KDE_INSTALL_DATADIR}/licenses/numbered-task-manager"
    FILES_MATCHING PATTERN "*.txt"
)
