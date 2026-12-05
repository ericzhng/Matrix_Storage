cmake_minimum_required(VERSION 3.16)

project(hb_io_new
  VERSION 1.0.0
  DESCRIPTION "Patched C++ Harwell-Boeing (HB) sparse matrix I/O library (namespace hb_io)"
  LANGUAGES CXX
)

option(HB_NEW_BUILD_TESTS "Build unit tests" ON)

include(CTest)
include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# C++ Library
# ------------------------------------------------------------------------------
add_library(hb_new_io_cpp
  cpp/hb_io.cpp
)
add_library(hb_new::cpp ALIAS hb_new_io_cpp)

target_compile_features(hb_new_io_cpp PUBLIC cxx_std_11)
target_include_directories(hb_new_io_cpp
  PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
)

if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
  target_compile_options(hb_new_io_cpp PRIVATE -Wall -Wextra)
elseif(MSVC)
  target_compile_options(hb_new_io_cpp PRIVATE /W4)
endif()

install(TARGETS hb_new_io_cpp ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
install(FILES include/hb_io.hpp include/hb_file.hpp DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND HB_NEW_BUILD_TESTS)
  set(HB_NEW_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  add_executable(test_hb_new_io_cpp tests/test_hb_io.cpp)
  target_link_libraries(test_hb_new_io_cpp PRIVATE hb_new::cpp)
  if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(test_hb_new_io_cpp PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(test_hb_new_io_cpp PRIVATE /W4)
  endif()
  add_test(NAME hb_new_io_cpp_test COMMAND test_hb_new_io_cpp "${HB_NEW_DATA_DIR}")
endif()
