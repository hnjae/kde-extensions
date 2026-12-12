# SPDX-FileCopyrightText: 2026 KIM Hyunjae
# SPDX-License-Identifier: AGPL-3.0-or-later

cmake_minimum_required(VERSION 3.25)

project(kwin-run-or-raise-launcher LANGUAGES CXX)

find_package(Qt6 REQUIRED COMPONENTS Core DBus)
find_package(KF6CoreAddons REQUIRED)
find_package(KF6KIO REQUIRED)
find_package(KF6Service REQUIRED)

add_executable(kwin-run-or-raise-launcher main.cpp)
target_compile_options(kwin-run-or-raise-launcher PRIVATE -Wall -Wextra -Werror)
target_link_libraries(kwin-run-or-raise-launcher PRIVATE
    Qt6::Core
    Qt6::DBus
    KF6::CoreAddons
    KF6::KIOCore
    KF6::Service
)
install(TARGETS kwin-run-or-raise-launcher
    RUNTIME DESTINATION libexec
)
