# UI steps: steps/glacier-filemuncher.steps runs in the application (libglacierapp 1.2.11 runs GLACIER_TEST_STEPS)
# in a home folder with test files. Screenshots go to build/screenshots, which the CI uploads.
find_package(Glacier 1.2.11 COMPONENTS App REQUIRED)

# The QML module of the application as it is installed
add_custom_target(ui-steps-qml ALL
	COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/src/qml/api
		${CMAKE_CURRENT_BINARY_DIR}/qml/org/nemomobile/filemuncher)

add_test(NAME ui_steps COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/ui-steps-home.sh ${CMAKE_CURRENT_BINARY_DIR}/ui-steps-home
	$<TARGET_FILE:glacier-filemuncher>)
set(UI_STEPS_ENVIRONMENT
	QT_QPA_PLATFORM=offscreen
	GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/steps/glacier-filemuncher.steps
	GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots)
set_tests_properties(ui_steps PROPERTIES
	TIMEOUT 300
	ENVIRONMENT "${UI_STEPS_ENVIRONMENT}"
	ENVIRONMENT_MODIFICATION "QML_IMPORT_PATH=path_list_prepend:${CMAKE_CURRENT_BINARY_DIR}/qml")

# Files whose names need encoding in a URL (space, #, %, non-ASCII) open with the right URL: the offscreen platform
# prints the URL that the app asks to open, tests/open-file-url.sh looks for it
add_test(NAME open_file_url COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/open-file-url.sh
	${CMAKE_CURRENT_BINARY_DIR}/open-file-url-home $<TARGET_FILE:glacier-filemuncher>)
set_tests_properties(open_file_url PROPERTIES
	ENVIRONMENT "QT_QPA_PLATFORM=offscreen;GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/steps/open-file-url.steps"
	ENVIRONMENT_MODIFICATION "QML_IMPORT_PATH=path_list_prepend:${CMAKE_CURRENT_BINARY_DIR}/qml")
