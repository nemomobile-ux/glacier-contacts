add_executable(ut_avatarstore ut_avatarstore.cpp ${CMAKE_SOURCE_DIR}/src/avatarstore.cpp)
target_include_directories(ut_avatarstore PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(ut_avatarstore Qt6::Gui Qt6::Test)

add_test(NAME ut_avatarstore COMMAND ut_avatarstore)
set_tests_properties(ut_avatarstore PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
