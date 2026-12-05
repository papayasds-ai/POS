cmake_minimum_required(VERSION 3.14)
project(restaurant_pos_kds LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Flutter Windows SDK
find_package(flutter_windows REQUIRED)

# Application
add_executable(${BINARY_NAME} WIN32
  "flutter_window.cpp"
  "utils.cpp"
  "main.cpp"
  "resources.rc"
)

# Resources
target_compile_options(${BINARY_NAME} PRIVATE
  $<$<CXX_COMPILER_ID:MSVC>:/utf-8>
)

flutter_windows_add_resources(${BINARY_NAME} "resources.rc")

target_link_libraries(${BINARY_NAME} PRIVATE flutter_windows)

# Install
install(TARGETS ${BINARY_NAME}
  RUNTIME DESTINATION .
  BUNDLE DESTINATION .
)

install(FILES
  "flutter_window.h"
  DESTINATION include/${BINARY_NAME}
)