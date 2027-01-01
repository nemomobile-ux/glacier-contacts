add_executable(ut_contactlistwidget main.cpp)
target_compile_definitions(ut_contactlistwidget PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(ut_contactlistwidget Qt6::Gui Qt6::Qml Qt6::QuickTest)

add_test(NAME ut_contactlistwidget COMMAND ut_contactlistwidget)
set_tests_properties(ut_contactlistwidget PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
