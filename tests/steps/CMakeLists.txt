# Scripted UI test: libglacierapp runs the steps of glacier-contacts.steps in the app and saves the screenshots in
# build/screenshots, where the CI picks them up. The app runs in a new home folder with an empty address book, so the
# data of the user stays untouched. contacts.vcf: the invented people of nemomobile-ux/nemo-data; Liam Murphy has a
# photo (a file), Oliver Smith has one in the vCard (base64). The contacts library saves an import only with a session
# bus: dbus-run-session gives the app its own, without service activation (session-bus.conf).
pkg_check_modules(GLACIERAPP_STEPS REQUIRED glacierapp>=1.2.13)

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
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;${HOME_ENVIRONMENT}")

# The photo picker fails until glacier-gallery #50 (a QML plugin for TrackerGalleryModel) is merged and push() of the
# Nemo ApplicationWindow returns the page. ctest lists it as "Not Run (Disabled)"; remove DISABLED then.
add_test(NAME ui_steps_photo_picker COMMAND dbus-run-session --config-file=${CMAKE_CURRENT_SOURCE_DIR}/session-bus.conf --
    $<TARGET_FILE:glacier-contacts>)
set_tests_properties(ui_steps_photo_picker PROPERTIES
    DISABLED TRUE
    FIXTURES_REQUIRED ui_steps_home
    TIMEOUT 300
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1;\
GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/glacier-contacts-photo-picker.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;${HOME_ENVIRONMENT}")
