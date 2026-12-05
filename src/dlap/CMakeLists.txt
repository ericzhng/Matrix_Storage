cmake_minimum_required(VERSION 3.16)

project(dlap_io
  VERSION 1.0.0
  DESCRIPTION "DLAP sparse matrix I/O library (Fortran 90)"
  LANGUAGES Fortran
)

option(DLAP_IO_BUILD_TESTS "Build unit tests" ON)

include(CTest)
include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# Fortran 90 Library
# ------------------------------------------------------------------------------
set(DLAP_IO_FORTRAN_MOD_DIR "${CMAKE_CURRENT_BINARY_DIR}/mod")

add_library(dlap_io_f90
  f90/dlap_io.f90
)
add_library(dlap_io::f90 ALIAS dlap_io_f90)

set_target_properties(dlap_io_f90 PROPERTIES
  Fortran_MODULE_DIRECTORY "${DLAP_IO_FORTRAN_MOD_DIR}"
)
target_include_directories(dlap_io_f90
  PUBLIC
    $<BUILD_INTERFACE:${DLAP_IO_FORTRAN_MOD_DIR}>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/mod>
)

if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
  target_compile_options(dlap_io_f90 PRIVATE -Wall -Wextra)
endif()

install(TARGETS dlap_io_f90 ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
install(DIRECTORY "${DLAP_IO_FORTRAN_MOD_DIR}/" DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/mod" FILES_MATCHING PATTERN "*.mod")

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND DLAP_IO_BUILD_TESTS)
  set(DLAP_IO_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  add_executable(test_dlap_io_f90 tests/test_dlap_io.f90)
  target_link_libraries(test_dlap_io_f90 PRIVATE dlap_io::f90)
  if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
    target_compile_options(test_dlap_io_f90 PRIVATE -Wall -Wextra)
  endif()
  add_test(NAME dlap_io_f90_test COMMAND test_dlap_io_f90 "${DLAP_IO_DATA_DIR}")
endif()
