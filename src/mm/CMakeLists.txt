cmake_minimum_required(VERSION 3.16)

project(mm_io
  VERSION 1.0.0
  DESCRIPTION "Matrix Market (MM) sparse matrix I/O library (C, Fortran)"
  LANGUAGES NONE
)

option(MM_IO_BUILD_C       "Build the C library"       ON)
option(MM_IO_BUILD_FORTRAN "Build the Fortran library" ON)
option(MM_IO_BUILD_TESTS   "Build unit tests"          ON)

include(CTest)

if(MM_IO_BUILD_C)
  enable_language(C)
endif()
if(MM_IO_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# C Library
# ------------------------------------------------------------------------------
if(MM_IO_BUILD_C)
  add_library(mm_io_c
    c/mm_io.c
  )
  add_library(mm_io::c ALIAS mm_io_c)

  target_compile_features(mm_io_c PUBLIC c_std_99)
  target_include_directories(mm_io_c
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(mm_io_c PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(mm_io_c PRIVATE /W4)
  endif()

  if(UNIX)
    target_link_libraries(mm_io_c PRIVATE m)
  endif()

  install(TARGETS mm_io_c ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/mm_io.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# Fortran Library
# ------------------------------------------------------------------------------
if(MM_IO_BUILD_FORTRAN)
  add_library(mm_io_f
    fortran/mm_io.f
  )
  add_library(mm_io::fortran ALIAS mm_io_f)

  if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
    target_compile_options(mm_io_f PRIVATE -Wall -Wextra)
  endif()

  install(TARGETS mm_io_f ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND MM_IO_BUILD_TESTS)
  set(MM_IO_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  if(MM_IO_BUILD_C)
    add_executable(test_mm_io_c tests/test_mm_io.c)
    target_link_libraries(test_mm_io_c PRIVATE mm_io::c)
    if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(test_mm_io_c PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(test_mm_io_c PRIVATE /W4)
    endif()
    add_test(NAME mm_io_c_test COMMAND test_mm_io_c "${MM_IO_DATA_DIR}")
  endif()

  if(MM_IO_BUILD_FORTRAN)
    add_executable(test_mm_io_f tests/test_mm_io.f)
    target_link_libraries(test_mm_io_f PRIVATE mm_io::fortran)
    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(test_mm_io_f PRIVATE -Wall -Wextra)
    endif()
    add_test(NAME mm_io_f_test COMMAND test_mm_io_f "${MM_IO_DATA_DIR}")
  endif()
endif()
