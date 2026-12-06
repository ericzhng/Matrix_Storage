cmake_minimum_required(VERSION 3.16)

project(st_and_dsp
  VERSION 1.0.0
  DESCRIPTION "Sparse Triplet (ST) and DSP format conversion tools (Fortran 90)"
  LANGUAGES NONE
)

option(ST_AND_DSP_BUILD_FORTRAN "Build the Fortran 90 executables" ON)
option(ST_AND_DSP_BUILD_TESTS   "Build unit tests"               ON)

include(CTest)

if(ST_AND_DSP_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# Fortran 90 Executables
# ------------------------------------------------------------------------------
if(ST_AND_DSP_BUILD_FORTRAN)
  foreach(_target IN ITEMS dsp_to_st st_to_dsp)
    add_executable(${_target} f90/${_target}.f90)
    add_executable(st_and_dsp::${_target} ALIAS ${_target})

    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(${_target} PRIVATE -Wall -Wextra)
    endif()

    install(TARGETS ${_target} RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
  endforeach()
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND ST_AND_DSP_BUILD_TESTS AND ST_AND_DSP_BUILD_FORTRAN)
  file(COPY
    "${CMAKE_CURRENT_SOURCE_DIR}/data/kershaw.dsp"
    "${CMAKE_CURRENT_SOURCE_DIR}/data/kershaw.st"
    DESTINATION "${CMAKE_CURRENT_BINARY_DIR}"
  )

  add_test(
    NAME dsp_to_st_kershaw_test
    COMMAND dsp_to_st kershaw.dsp
    WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
  )
  add_test(
    NAME st_to_dsp_kershaw_test
    COMMAND st_to_dsp kershaw.st
    WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
  )
endif()
