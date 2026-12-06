cmake_minimum_required(VERSION 3.16)

project(cc_and_st
  VERSION 1.0.0
  DESCRIPTION "Compressed Column (CC) and Sparse Triplet (ST) conversion libraries (C, C++, Fortran 90)"
  LANGUAGES NONE
)

option(CC_AND_ST_BUILD_C       "Build the C libraries"          ON)
option(CC_AND_ST_BUILD_CPP     "Build the C++ libraries"        ON)
option(CC_AND_ST_BUILD_FORTRAN "Build the Fortran 90 libraries" ON)
option(CC_AND_ST_BUILD_TESTS   "Build unit tests"               ON)

include(CTest)

if(CC_AND_ST_BUILD_C)
  enable_language(C)
endif()
if(CC_AND_ST_BUILD_CPP)
  enable_language(CXX)
endif()
if(CC_AND_ST_BUILD_FORTRAN)
  enable_language(Fortran)
endif()

include(GNUInstallDirs)

# ------------------------------------------------------------------------------
# C Libraries
# ------------------------------------------------------------------------------
if(CC_AND_ST_BUILD_C)
  foreach(_target IN ITEMS cc_to_st st_to_cc)
    add_library(${_target}_c c/${_target}.c)
    add_library(cc_and_st::${_target}_c ALIAS ${_target}_c)

    target_compile_features(${_target}_c PUBLIC c_std_99)
    target_include_directories(${_target}_c
      PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
    )

    if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(${_target}_c PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(${_target}_c PRIVATE /W4)
    endif()

    if(UNIX)
      target_link_libraries(${_target}_c PRIVATE m)
    endif()

    install(TARGETS ${_target}_c ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
    install(FILES include/${_target}.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
  endforeach()
endif()

# ------------------------------------------------------------------------------
# C++ Libraries
# ------------------------------------------------------------------------------
if(CC_AND_ST_BUILD_CPP)
  foreach(_target IN ITEMS cc_to_st st_to_cc)
    add_library(${_target}_cpp cpp/${_target}.cpp)
    add_library(cc_and_st::${_target}_cpp ALIAS ${_target}_cpp)

    target_compile_features(${_target}_cpp PUBLIC cxx_std_11)
    target_include_directories(${_target}_cpp
      PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
    )

    if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
      target_compile_options(${_target}_cpp PRIVATE -Wall -Wextra)
    elseif(MSVC)
      target_compile_options(${_target}_cpp PRIVATE /W4)
    endif()

    install(TARGETS ${_target}_cpp ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
    install(FILES include/${_target}.hpp DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
  endforeach()
endif()

# ------------------------------------------------------------------------------
# Fortran 90 Libraries
# ------------------------------------------------------------------------------
if(CC_AND_ST_BUILD_FORTRAN)
  foreach(_target IN ITEMS cc_to_st st_to_cc)
    add_library(${_target}_f90 f90/${_target}.f90)
    add_library(cc_and_st::${_target}_f90 ALIAS ${_target}_f90)

    if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
      target_compile_options(${_target}_f90 PRIVATE -Wall -Wextra)
    endif()

    install(TARGETS ${_target}_f90 ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  endforeach()
endif()

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
if(BUILD_TESTING AND CC_AND_ST_BUILD_TESTS)
  file(COPY "${CMAKE_CURRENT_SOURCE_DIR}/data/west_st.txt"
    DESTINATION "${CMAKE_CURRENT_BINARY_DIR}"
  )

  if(CC_AND_ST_BUILD_C)
    foreach(_target IN ITEMS cc_to_st st_to_cc)
      add_executable(test_${_target}_c tests/test_${_target}.c)
      target_link_libraries(test_${_target}_c PRIVATE cc_and_st::${_target}_c)
      if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
        target_compile_options(test_${_target}_c PRIVATE -Wall -Wextra)
      elseif(MSVC)
        target_compile_options(test_${_target}_c PRIVATE /W4)
      endif()
      add_test(
        NAME ${_target}_c_test
        COMMAND test_${_target}_c
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
      )
    endforeach()
  endif()

  if(CC_AND_ST_BUILD_CPP)
    foreach(_target IN ITEMS cc_to_st st_to_cc)
      add_executable(test_${_target}_cpp tests/test_${_target}.cpp)
      target_link_libraries(test_${_target}_cpp PRIVATE cc_and_st::${_target}_cpp)
      if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
        target_compile_options(test_${_target}_cpp PRIVATE -Wall -Wextra)
      elseif(MSVC)
        target_compile_options(test_${_target}_cpp PRIVATE /W4)
      endif()
      add_test(
        NAME ${_target}_cpp_test
        COMMAND test_${_target}_cpp
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
      )
    endforeach()
  endif()

  if(CC_AND_ST_BUILD_FORTRAN)
    foreach(_target IN ITEMS cc_to_st st_to_cc)
      add_executable(test_${_target}_f90 tests/test_${_target}.f90)
      target_link_libraries(test_${_target}_f90 PRIVATE cc_and_st::${_target}_f90)
      if(CMAKE_Fortran_COMPILER_ID MATCHES "GNU")
        target_compile_options(test_${_target}_f90 PRIVATE -Wall -Wextra)
      endif()
      add_test(
        NAME ${_target}_f90_test
        COMMAND test_${_target}_f90
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
      )
    endforeach()
  endif()
endif()
