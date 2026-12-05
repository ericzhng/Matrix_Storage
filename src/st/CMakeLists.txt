cmake_minimum_required(VERSION 3.16)

project(st_io
  VERSION 1.0.0
  DESCRIPTION "Sparse Triplet (ST) matrix I/O library (C, C++, Fortran 90)"
  LANGUAGES NONE
)

option(ST_IO_BUILD_C       "Build the C library"          ON)
option(ST_IO_BUILD_CPP     "Build the C++ library"        ON)
option(ST_IO_BUILD_FORTRAN "Build the Fortran 90 library" ON)
option(ST_IO_BUILD_TESTS   "Build unit tests"             ON)

include(CTest)

if(ST_IO_BUILD_C)
  enable_language(C)
endif()
if(ST_IO_BUILD_CPP)
  enable_language(CXX)
endif()
if(ST_IO_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# C Library
# ------------------------------------------------------------------------------
if(ST_IO_BUILD_C)
  add_library(st_io_c
    c/st_io.c
  )
  add_library(st_io::c ALIAS st_io_c)

  target_compile_features(st_io_c PUBLIC c_std_99)
  target_include_directories(st_io_c
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(st_io_c PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(st_io_c PRIVATE /W4)
  endif()

  if(UNIX)
    target_link_libraries(st_io_c PRIVATE m)
  endif()

  install(TARGETS st_io_c ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/st_io.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# C++ Library
# ------------------------------------------------------------------------------
if(ST_IO_BUILD_CPP)
  add_library(st_io_cpp
    cpp/st_io.cpp
  )
  add_library(st_io::cpp ALIAS st_io_cpp)

  target_compile_features(st_io_cpp PUBLIC cxx_std_11)
  target_include_directories(st_io_cpp
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(st_io_cpp PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(st_io_cpp PRIVATE /W4)
  endif()

  install(TARGETS st_io_cpp ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/st_io.hpp DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# Fortran 90 Library
# ------------------------------------------------------------------------------
if(ST_IO_BUILD_FORTRAN)
  set(ST_IO_FORTRAN_MOD_DIR "${CMAKE_CURRENT_BINARY_DIR}/mod")

  add_library(st_io_f90
    f90/st_io.f90
  )
  add_library(st_io::f90 ALIAS st_io_f90)

  set_target_properties(st_io_f90 PROPERTIES
    Fortran_MODULE_DIRECTORY "${ST_IO_FORTRAN_MOD_DIR}"
  )
  target_include_directories(st_io_f90
    PUBLIC
      $<BUILD_INTERFACE:${ST_IO_FORTRAN_MOD_DIR}>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/mod>
  )

  if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
    target_compile_options(st_io_f90 PRIVATE -Wall -Wextra)
  endif()

  install(TARGETS st_io_f90 ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(DIRECTORY "${ST_IO_FORTRAN_MOD_DIR}/" DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/mod" FILES_MATCHING PATTERN "*.mod")
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND ST_IO_BUILD_TESTS)
  set(ST_IO_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  if(ST_IO_BUILD_C)
    add_executable(test_st_io_c tests/test_st_io.c)
    target_link_libraries(test_st_io_c PRIVATE st_io::c)
    if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(test_st_io_c PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(test_st_io_c PRIVATE /W4)
    endif()
    add_test(NAME st_io_c_test COMMAND test_st_io_c "${ST_IO_DATA_DIR}")
  endif()

  if(ST_IO_BUILD_CPP)
    add_executable(test_st_io_cpp tests/test_st_io.cpp)
    target_link_libraries(test_st_io_cpp PRIVATE st_io::cpp)
    if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(test_st_io_cpp PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(test_st_io_cpp PRIVATE /W4)
    endif()
    add_test(NAME st_io_cpp_test COMMAND test_st_io_cpp "${ST_IO_DATA_DIR}")
  endif()

  if(ST_IO_BUILD_FORTRAN)
    add_executable(test_st_io_f90 tests/test_st_io.f90)
    target_link_libraries(test_st_io_f90 PRIVATE st_io::f90)
    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(test_st_io_f90 PRIVATE -Wall -Wextra)
    endif()
    add_test(NAME st_io_f90_test COMMAND test_st_io_f90 "${ST_IO_DATA_DIR}")
  endif()
endif()
