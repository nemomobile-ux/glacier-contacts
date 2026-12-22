add_executable(ut_contactavatarimage main.cpp)
target_compile_definitions(ut_contactavatarimage PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(ut_contactavatarimage Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickTest)

add_test(NAME ut_contactavatarimage COMMAND ut_contactavatarimage)
set_tests_properties(ut_contactavatarimage PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;\
QML_IMPORT_PATH=${CMAKE_CURRENT_SOURCE_DIR}/imports:${CMAKE_SOURCE_DIR}/tests/ut_contacteditpage/imports")
