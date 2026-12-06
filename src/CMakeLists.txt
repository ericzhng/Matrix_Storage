cmake_minimum_required(VERSION 3.16)

project(matrix_storage
  VERSION 1.0.0
  DESCRIPTION "Matrix Storage I/O and Format Conversion Libraries"
  LANGUAGES NONE
)

include(CTest)

# Format I/O libraries
add_subdirectory(cc)
add_subdirectory(dlap)
add_subdirectory(hb)
add_subdirectory(hb-new)
add_subdirectory(mm)
add_subdirectory(mm-official)
add_subdirectory(st)

# Format conversion libraries & tools
add_subdirectory(cc_and_st)
add_subdirectory(hb_and_st)
add_subdirectory(st_and_dsp)
add_subdirectory(st_to_mm)
add_subdirectory(st_to_msm)
