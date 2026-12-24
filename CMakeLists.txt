cmake_minimum_required(VERSION 3.10)

project(glacier-contacts
	VERSION 0.9
	DESCRIPTION "The Glacier contacts")

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_INSTALL_PREFIX /usr)

include(FeatureSummary)
include(GNUInstallDirs)

set(INSTALL_QML_IMPORT_DIR "${CMAKE_INSTALL_FULL_LIBDIR}/qt6/qml"
        CACHE PATH "Custom QML import installation directory")

set(QT_MIN_VERSION "6.0.0")
find_package(PkgConfig REQUIRED)
find_package(Qt6 COMPONENTS DBus Gui Qml Quick LinguistTools REQUIRED)
pkg_search_module(GLACIERAPP REQUIRED glacierapp IMPORTED_TARGET)

add_subdirectory(src)

option(BUILD_TESTS "Build the tests" OFF)
if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# Translations
file(GLOB TS_FILES translations/*.ts)
qt6_add_translation(QM_FILES ${TS_FILES})
add_custom_target(translations DEPENDS ${QM_FILES})
add_dependencies(glacier-contacts translations)

install(FILES ${QM_FILES}
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-contacts/translations)

install(FILES glacier-contacts.desktop
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/applications)
install(FILES icons/icon-app-contacts.png
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-contacts)
install(FILES data/org.nemomobile.qmlcontacts.service
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/dbus-1/services)
