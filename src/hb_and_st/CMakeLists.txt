cmake_minimum_required(VERSION 3.16)

project(hb_and_st
  VERSION 1.0.0
  DESCRIPTION "Harwell-Boeing (HB) and Sparse Triplet (ST) conversion tools (Fortran 90)"
  LANGUAGES NONE
)

option(HB_AND_ST_BUILD_FORTRAN "Build the Fortran 90 executables" ON)
option(HB_AND_ST_BUILD_TESTS   "Build unit tests"               ON)

include(CTest)

if(HB_AND_ST_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# Fortran 90 Executables
# ------------------------------------------------------------------------------
if(HB_AND_ST_BUILD_FORTRAN)
  if(NOT TARGET hb_io::f90)
    set(HB_IO_BUILD_C OFF CACHE BOOL "" FORCE)
    set(HB_IO_BUILD_CPP OFF CACHE BOOL "" FORCE)
    set(HB_IO_BUILD_TESTS OFF CACHE BOOL "" FORCE)
    add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/../hb" "${CMAKE_CURRENT_BINARY_DIR}/hb_io" EXCLUDE_FROM_ALL)
  endif()

  foreach(_target IN ITEMS hb_to_st st_to_hb)
    add_executable(${_target} f90/${_target}.f90)
    add_executable(hb_and_st::${_target} ALIAS ${_target})

    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(${_target} PRIVATE -Wall -Wextra)
    endif()

    install(TARGETS ${_target} RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
  endforeach()

  target_link_libraries(st_to_hb PRIVATE hb_io::f90)
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND HB_AND_ST_BUILD_TESTS AND HB_AND_ST_BUILD_FORTRAN)
  set(HB_AND_ST_DATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/data")

  add_test(
    NAME hb_to_st_5by5_test
    COMMAND hb_to_st "${HB_AND_ST_DATA_DIR}/5by5_rua.hb" "${CMAKE_CURRENT_BINARY_DIR}/5by5_from_hb.st"
  )
  add_test(
    NAME st_to_hb_5by5_test
    COMMAND st_to_hb "${HB_AND_ST_DATA_DIR}/5by5.st" "${CMAKE_CURRENT_BINARY_DIR}/5by5_from_st.hb"
  )
  add_test(
    NAME hb_to_st_kershaw_test
    COMMAND hb_to_st "${HB_AND_ST_DATA_DIR}/kershaw_rua.hb" "${CMAKE_CURRENT_BINARY_DIR}/kershaw_from_hb.st"
  )
  add_test(
    NAME st_to_hb_kershaw_test
    COMMAND st_to_hb "${HB_AND_ST_DATA_DIR}/kershaw.st" "${CMAKE_CURRENT_BINARY_DIR}/kershaw_from_st.hb"
  )
endif()
