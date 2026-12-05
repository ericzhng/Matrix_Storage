cmake_minimum_required(VERSION 3.16)

project(cc_io
  VERSION 1.0.0
  DESCRIPTION "Compressed Column (CC) sparse matrix I/O library (C, C++, Fortran 90)"
  LANGUAGES NONE
)

option(CC_IO_BUILD_C       "Build the C library"          ON)
option(CC_IO_BUILD_CPP     "Build the C++ library"        ON)
option(CC_IO_BUILD_FORTRAN "Build the Fortran 90 library" ON)
option(CC_IO_BUILD_TESTS   "Build unit tests"             ON)

include(CTest)

if(CC_IO_BUILD_C)
  enable_language(C)
endif()
if(CC_IO_BUILD_CPP)
  enable_language(CXX)
endif()
if(CC_IO_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# C Library
# ------------------------------------------------------------------------------
if(CC_IO_BUILD_C)

  add_library(cc_io_c c/cc_io.c)
  add_library(cc_io::c ALIAS cc_io_c)

  target_compile_features(cc_io_c PUBLIC c_std_99)
  target_include_directories(cc_io_c
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(cc_io_c PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(cc_io_c PRIVATE /W4)
  endif()

  if(UNIX)
    target_link_libraries(cc_io_c PRIVATE m)
  endif()

  install(TARGETS cc_io_c ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/cc_io.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# C++ Library
# ------------------------------------------------------------------------------
if(CC_IO_BUILD_CPP)

  add_library(cc_io_cpp
    cpp/cc_io.cpp
  )
  add_library(cc_io::cpp ALIAS cc_io_cpp)

  target_compile_features(cc_io_cpp PUBLIC cxx_std_11)
  target_include_directories(cc_io_cpp
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(cc_io_cpp PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(cc_io_cpp PRIVATE /W4)
  endif()

  install(TARGETS cc_io_cpp ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/cc_io.hpp DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# Fortran 90 Library
# ------------------------------------------------------------------------------
if(CC_IO_BUILD_FORTRAN)

  set(CC_IO_FORTRAN_MOD_DIR "${CMAKE_CURRENT_BINARY_DIR}/mod")

  add_library(cc_io_f90
    f90/cc_io.f90
  )
  add_library(cc_io::f90 ALIAS cc_io_f90)

  set_target_properties(cc_io_f90 PROPERTIES
    Fortran_MODULE_DIRECTORY "${CC_IO_FORTRAN_MOD_DIR}"
  )
  target_include_directories(cc_io_f90
    PUBLIC
      $<BUILD_INTERFACE:${CC_IO_FORTRAN_MOD_DIR}>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/mod>
  )

  if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
    target_compile_options(cc_io_f90 PRIVATE -Wall -Wextra)
  endif()

  install(TARGETS cc_io_f90 ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(DIRECTORY "${CC_IO_FORTRAN_MOD_DIR}/" DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/mod" FILES_MATCHING PATTERN "*.mod")
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND CC_IO_BUILD_TESTS)
  set(CC_IO_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  if(CC_IO_BUILD_C)
    add_executable(test_cc_io_c tests/test_cc_io.c)
    target_link_libraries(test_cc_io_c PRIVATE cc_io::c)
    if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(test_cc_io_c PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(test_cc_io_c PRIVATE /W4)
    endif()
    add_test(NAME cc_io_c_test COMMAND test_cc_io_c "${CC_IO_DATA_DIR}")
  endif()

  if(CC_IO_BUILD_CPP)
    add_executable(test_cc_io_cpp tests/test_cc_io.cpp)
    target_link_libraries(test_cc_io_cpp PRIVATE cc_io::cpp)
    if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(test_cc_io_cpp PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(test_cc_io_cpp PRIVATE /W4)
    endif()
    add_test(NAME cc_io_cpp_test COMMAND test_cc_io_cpp "${CC_IO_DATA_DIR}")
  endif()

  if(CC_IO_BUILD_FORTRAN)
    add_executable(test_cc_io_f90 tests/test_cc_io.f90)
    target_link_libraries(test_cc_io_f90 PRIVATE cc_io::f90)
    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(test_cc_io_f90 PRIVATE -Wall -Wextra)
    endif()
    add_test(NAME cc_io_f90_test COMMAND test_cc_io_f90 "${CC_IO_DATA_DIR}")
  endif()
endif()
