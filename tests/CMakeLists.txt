# UI steps: steps/glacier-filemuncher.steps runs in the application (libglacierapp 1.2.11 runs GLACIER_TEST_STEPS)
# in a home folder with test files. Screenshots go to build/screenshots, which the CI uploads.
find_package(Glacier 1.2.11 COMPONENTS App REQUIRED)

# The QML module of the application as it is installed
add_custom_target(ui-steps-qml ALL
	COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/src/qml/api
		${CMAKE_CURRENT_BINARY_DIR}/qml/Nemo/Filemuncher)

# The QML module of the app; the share page with the stub org.glacier.transferengine
set(UI_STEPS_IMPORT_PATH
	QML_IMPORT_PATH=path_list_prepend:${CMAKE_CURRENT_BINARY_DIR}/qml
	QML_IMPORT_PATH=path_list_prepend:${CMAKE_CURRENT_SOURCE_DIR}/stubs)

add_test(NAME ui_steps COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/ui-steps-home.sh ${CMAKE_CURRENT_BINARY_DIR}/ui-steps-home
	$<TARGET_FILE:glacier-filemuncher>)
set(UI_STEPS_ENVIRONMENT
	QT_QPA_PLATFORM=offscreen
	GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/steps/glacier-filemuncher.steps
	GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots)
set_tests_properties(ui_steps PROPERTIES
	TIMEOUT 300
	ENVIRONMENT "${UI_STEPS_ENVIRONMENT}"
	ENVIRONMENT_MODIFICATION "${UI_STEPS_IMPORT_PATH}")

# Files whose names need encoding in a URL (space, #, %, non-ASCII) open with the right URL: the offscreen platform
# prints the URL that the app asks to open, tests/open-file-url.sh looks for it
add_test(NAME open_file_url COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/open-file-url.sh
	${CMAKE_CURRENT_BINARY_DIR}/open-file-url-home $<TARGET_FILE:glacier-filemuncher>)
set_tests_properties(open_file_url PROPERTIES
	ENVIRONMENT "QT_QPA_PLATFORM=offscreen;GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/steps/open-file-url.steps"
	ENVIRONMENT_MODIFICATION "QML_IMPORT_PATH=path_list_prepend:${CMAKE_CURRENT_BINARY_DIR}/qml")

# FileTools reads a text file. The asan job finds leaks here; the application itself leaks inside Qt.
find_package(Qt6 COMPONENTS Test REQUIRED)
add_executable(tst_filetools
	tst_filetools.cpp
	../src/filetools.cpp
	../src/txtfilereader.cpp)
target_include_directories(tst_filetools PRIVATE ../src)
target_link_libraries(tst_filetools
	Qt6::Core
	Qt6::Test)
add_test(NAME tst_filetools COMMAND tst_filetools)
set_tests_properties(tst_filetools PROPERTIES ENVIRONMENT "ASAN_OPTIONS=detect_leaks=1")

# Every QML file of the application compiles: a file that no page opens yet still has to load
file(STRINGS ${CMAKE_SOURCE_DIR}/src/qml/glacier-filemuncher.qrc QML_FILES REGEX "<file>.*\\.qml</file>")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${CMAKE_SOURCE_DIR}/src/qml/glacier-filemuncher.qrc)
set(QML_FILES_STEPS "waitfor pageStack.depth === 1 && !pageStack.busy\n")
foreach(LINE ${QML_FILES})
	string(REGEX REPLACE ".*<file>(.*)</file>.*" "\\1" QML_FILE "${LINE}")
	string(APPEND QML_FILES_STEPS "js (c => { if (c.status !== Component.Ready) throw new Error(c.errorString()) })"
		"(Qt.createComponent(\"qrc:/${QML_FILE}\"))\n")
endforeach()
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/qml-files-load.steps "${QML_FILES_STEPS}")
add_test(NAME qml_files_load COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/ui-steps-home.sh
	${CMAKE_CURRENT_BINARY_DIR}/qml-files-load-home $<TARGET_FILE:glacier-filemuncher>)
set_tests_properties(qml_files_load PROPERTIES
	ENVIRONMENT "QT_QPA_PLATFORM=offscreen;GLACIER_TEST_STEPS=${CMAKE_CURRENT_BINARY_DIR}/qml-files-load.steps"
	ENVIRONMENT_MODIFICATION "${UI_STEPS_IMPORT_PATH}")

# The share action of a file and the share page (qmltestrunner, a stub org.glacier.transferengine)
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin
	/usr/lib/qt6/bin REQUIRED)
add_test(NAME qml_share COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_SOURCE_DIR}/stubs
	-import ${CMAKE_CURRENT_BINARY_DIR}/qml -input ${CMAKE_CURRENT_SOURCE_DIR}/qml)
set_tests_properties(qml_share PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
