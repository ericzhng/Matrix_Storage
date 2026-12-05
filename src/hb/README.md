# HB (Harwell-Boeing) Matrix I/O

I/O routines for sparse matrices stored in Harwell-Boeing (HB) format across **C**, **C++**, **Fortran 90**, and **MATLAB**.

## Directory Structure

```text
hb/
├── CMakeLists.txt      # CMake build & CTest configuration (C, C++, Fortran 90)
├── README.md
├── include/            # Public C and C++ headers (hb_io.h, hb_io.hpp)
├── c/                  # C implementation (hb_io.c)
├── cpp/                # C++ implementation (hb_io.cpp)
├── f90/                # Fortran 90 module implementation (hb_io.f90 / hb_file_module)
├── tests/              # C, C++, and Fortran 90 test drivers
├── data/               # Example HB matrix files (rua_32.txt, rse_5.txt, samples/)
├── matlab/src/         # MATLAB helper scripts (dm2hb.m, zm2hb.m, rdcoord.m)
├── legacy/             # Legacy Fortran 77 HB readers/samples
└── docs/               # Harwell-Boeing format reference HTML docs
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/hb -B src/hb/build -G Ninja -DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++ -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/hb/build
ctest --test-dir src/hb/build --output-on-failure
```

### CMake Options

- `HB_IO_BUILD_C` (default `ON`): Build `hb_io_c` (`hb_io::c`)
- `HB_IO_BUILD_CPP` (default `ON`): Build `hb_io_cpp` (`hb_io::cpp`)
- `HB_IO_BUILD_FORTRAN` (default `ON`): Build `hb_io_f90` (`hb_io::f90`)
- `HB_IO_BUILD_TESTS` (default `ON`): Build and register CTest executables
