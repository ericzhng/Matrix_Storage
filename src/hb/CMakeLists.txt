cmake_minimum_required(VERSION 3.16)

project(hb_io
  VERSION 1.0.0
  DESCRIPTION "Harwell-Boeing (HB) sparse matrix I/O library (C, C++, Fortran 90)"
  LANGUAGES NONE
)

option(HB_IO_BUILD_C       "Build the C library"          ON)
option(HB_IO_BUILD_CPP     "Build the C++ library"        ON)
option(HB_IO_BUILD_FORTRAN "Build the Fortran 90 library" ON)
option(HB_IO_BUILD_TESTS   "Build unit tests"             ON)

include(CTest)

if(HB_IO_BUILD_C)
  enable_language(C)
endif()
if(HB_IO_BUILD_CPP)
  enable_language(CXX)
endif()
if(HB_IO_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# C Library
# ------------------------------------------------------------------------------
if(HB_IO_BUILD_C)
  add_library(hb_io_c
    c/hb_io.c
  )
  add_library(hb_io::c ALIAS hb_io_c)

  target_compile_features(hb_io_c PUBLIC c_std_99)
  target_include_directories(hb_io_c
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(hb_io_c PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(hb_io_c PRIVATE /W4)
  endif()

  if(UNIX)
    target_link_libraries(hb_io_c PRIVATE m)
  endif()

  install(TARGETS hb_io_c ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/hb_io.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# C++ Library
# ------------------------------------------------------------------------------
if(HB_IO_BUILD_CPP)
  add_library(hb_io_cpp
    cpp/hb_io.cpp
  )
  add_library(hb_io::cpp ALIAS hb_io_cpp)

  target_compile_features(hb_io_cpp PUBLIC cxx_std_11)
  target_include_directories(hb_io_cpp
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(hb_io_cpp PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(hb_io_cpp PRIVATE /W4)
  endif()

  install(TARGETS hb_io_cpp ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/hb_io.hpp DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# Fortran 90 Library
# ------------------------------------------------------------------------------
if(HB_IO_BUILD_FORTRAN)
  set(HB_IO_FORTRAN_MOD_DIR "${CMAKE_CURRENT_BINARY_DIR}/mod")

  add_library(hb_io_f90
    f90/hb_io.f90
  )
  add_library(hb_io::f90 ALIAS hb_io_f90)

  set_target_properties(hb_io_f90 PROPERTIES
    Fortran_MODULE_DIRECTORY "${HB_IO_FORTRAN_MOD_DIR}"
  )
  target_include_directories(hb_io_f90
    PUBLIC
      $<BUILD_INTERFACE:${HB_IO_FORTRAN_MOD_DIR}>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/mod>
  )

  if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
    target_compile_options(hb_io_f90 PRIVATE -Wall -Wextra)
  endif()

  install(TARGETS hb_io_f90 ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(DIRECTORY "${HB_IO_FORTRAN_MOD_DIR}/" DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/mod" FILES_MATCHING PATTERN "*.mod")
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND HB_IO_BUILD_TESTS)
  set(HB_IO_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  if(HB_IO_BUILD_C)
    add_executable(test_hb_io_c tests/test_hb_io.c)
    target_link_libraries(test_hb_io_c PRIVATE hb_io::c)
    if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(test_hb_io_c PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(test_hb_io_c PRIVATE /W4)
    endif()
    add_test(NAME hb_io_c_test COMMAND test_hb_io_c "${HB_IO_DATA_DIR}")
  endif()

  if(HB_IO_BUILD_CPP)
    add_executable(test_hb_io_cpp tests/test_hb_io.cpp)
    target_link_libraries(test_hb_io_cpp PRIVATE hb_io::cpp)
    if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(test_hb_io_cpp PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(test_hb_io_cpp PRIVATE /W4)
    endif()
    add_test(NAME hb_io_cpp_test COMMAND test_hb_io_cpp "${HB_IO_DATA_DIR}")
  endif()

  if(HB_IO_BUILD_FORTRAN)
    add_executable(test_hb_io_f90 tests/test_hb_io.f90)
    target_link_libraries(test_hb_io_f90 PRIVATE hb_io::f90)
    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(test_hb_io_f90 PRIVATE -Wall -Wextra)
    endif()
    add_test(NAME hb_io_f90_test COMMAND test_hb_io_f90 "${HB_IO_DATA_DIR}")
  endif()
endif()
