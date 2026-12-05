cmake_minimum_required(VERSION 3.16)

project(mm_official
  VERSION 1.0.0
  DESCRIPTION "Official NIST Matrix Market (MM) I/O library (C, Fortran 77)"
  LANGUAGES NONE
)

option(MM_OFFICIAL_BUILD_C       "Build the C library"       ON)
option(MM_OFFICIAL_BUILD_FORTRAN "Build the Fortran library" ON)
option(MM_OFFICIAL_BUILD_TESTS   "Build unit tests"          ON)

include(CTest)

if(MM_OFFICIAL_BUILD_C)
  enable_language(C)
endif()
if(MM_OFFICIAL_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# C Library
# ------------------------------------------------------------------------------
if(MM_OFFICIAL_BUILD_C)
  add_library(mmio_c
    c/mmio.c
  )
  add_library(mmio::c ALIAS mmio_c)

  target_compile_features(mmio_c PUBLIC c_std_99)
  target_include_directories(mmio_c
    PUBLIC
      $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
      $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  )

  if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(mmio_c PRIVATE -Wall -Wextra)
  elseif(MSVC)
    target_compile_options(mmio_c PRIVATE /W4)
  endif()

  install(TARGETS mmio_c ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  install(FILES include/mmio.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
endif()

# ------------------------------------------------------------------------------
# Fortran Library
# ------------------------------------------------------------------------------
if(MM_OFFICIAL_BUILD_FORTRAN)
  add_library(mmio_f
    fortran/mmio.f
  )
  add_library(mmio::fortran ALIAS mmio_f)

  if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
    target_compile_options(mmio_f PRIVATE -Wall -Wextra)
  endif()

  install(TARGETS mmio_f ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND MM_OFFICIAL_BUILD_TESTS)
  set(MM_OFFICIAL_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  if(MM_OFFICIAL_BUILD_C)
    add_executable(example_read tests/example_read.c)
    target_link_libraries(example_read PRIVATE mmio::c)

    add_executable(example_write tests/example_write.c)
    target_link_libraries(example_write PRIVATE mmio::c)

    if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(example_read PRIVATE -Wall -Wextra)
      target_compile_options(example_write PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(example_read PRIVATE /W4)
      target_compile_options(example_write PRIVATE /W4)
    endif()

    add_test(NAME mmio_write_c_test COMMAND example_write)
    add_test(NAME mmio_read_c_test COMMAND example_read "${MM_OFFICIAL_DATA_DIR}/matrix_data.txt")
  endif()

  if(MM_OFFICIAL_BUILD_FORTRAN)
    add_executable(testio tests/testio.f)
    target_link_libraries(testio PRIVATE mmio::fortran)

    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(testio PRIVATE -Wall -Wextra)
    endif()

    add_test(NAME mmio_fortran_test COMMAND testio "${MM_OFFICIAL_DATA_DIR}/matrix_data.txt")
  endif()
endif()
