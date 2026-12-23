# Scripted UI test: libglacierapp runs the steps of glacier-contacts.steps in the app and saves the screenshots in
# build/screenshots, where the CI picks them up. The app runs in a new home folder with an empty address book, so the
# data of the user stays untouched. contacts.vcf: the invented people of nemomobile-ux/nemo-data; Liam Murphy has a
# photo (a file), Oliver Smith has one in the vCard (base64). The contacts library saves an import only with a session
# bus: dbus-run-session gives the app its own, without service activation (session-bus.conf).
pkg_check_modules(GLACIERAPP_STEPS REQUIRED glacierapp>=1.2.13)

# The pages import org.nemomobile.qmlcontacts, which the package installs from src/qml/api: the app gets the one of this
# tree, so the test needs no installed glacier-contacts
file(COPY ${CMAKE_SOURCE_DIR}/src/qml/api/
    DESTINATION ${CMAKE_CURRENT_BINARY_DIR}/imports/org/nemomobile/qmlcontacts)

set(HOME ${CMAKE_CURRENT_BINARY_DIR}/home)
set(HOME_ENVIRONMENT HOME=${HOME} XDG_DATA_HOME=${HOME}/.local/share XDG_CONFIG_HOME=${HOME}/.config
    XDG_CACHE_HOME=${HOME}/.cache)

add_test(NAME ui_steps_home COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/prepare-home.sh ${HOME})
set_tests_properties(ui_steps_home PROPERTIES
    FIXTURES_SETUP ui_steps_home
    ENVIRONMENT "${HOME_ENVIRONMENT}")

add_test(NAME ui_steps COMMAND dbus-run-session --config-file=${CMAKE_CURRENT_SOURCE_DIR}/session-bus.conf --
    $<TARGET_FILE:glacier-contacts>)
set_tests_properties(ui_steps PROPERTIES
    FIXTURES_REQUIRED ui_steps_home
    TIMEOUT 300
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1;\
GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/glacier-contacts.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;\
QML_IMPORT_PATH=${CMAKE_CURRENT_BINARY_DIR}/imports;${HOME_ENVIRONMENT}")

# The photo picker uses the QML module of glacier-gallery, which works outside the gallery since 0.5.6
add_test(NAME ui_steps_photo_picker COMMAND dbus-run-session --config-file=${CMAKE_CURRENT_SOURCE_DIR}/session-bus.conf --
    $<TARGET_FILE:glacier-contacts>)
set_tests_properties(ui_steps_photo_picker PROPERTIES
    FIXTURES_REQUIRED ui_steps_home
    TIMEOUT 300
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1;\
GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/glacier-contacts-photo-picker.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;\
QML_IMPORT_PATH=${CMAKE_CURRENT_BINARY_DIR}/imports;${HOME_ENVIRONMENT}")
