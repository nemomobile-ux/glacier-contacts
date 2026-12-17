add_executable(ut_contacteditpage main.cpp)
target_compile_definitions(ut_contacteditpage PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(ut_contacteditpage Qt6::QuickTest)

add_test(NAME ut_contacteditpage COMMAND ut_contacteditpage)
set_tests_properties(ut_contacteditpage PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QML_IMPORT_PATH=${CMAKE_CURRENT_SOURCE_DIR}/imports")
