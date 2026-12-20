add_executable(ut_contactcardpage main.cpp)
target_compile_definitions(ut_contactcardpage PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(ut_contactcardpage Qt6::Gui Qt6::Qml Qt6::QuickTest)

add_test(NAME ut_contactcardpage COMMAND ut_contactcardpage)
set_tests_properties(ut_contactcardpage PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;\
QML_IMPORT_PATH=${CMAKE_CURRENT_SOURCE_DIR}/imports:${CMAKE_SOURCE_DIR}/tests/ut_contacteditpage/imports")
