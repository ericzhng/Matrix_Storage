# CC (Compressed Column) Matrix I/O

I/O routines for sparse matrices stored in Compressed Column (CC) format across **C**, **C++**, **Fortran 90**, and **MATLAB/Octave**.

A CC matrix is stored in three text files sharing a common `<prefix>`:
- `<prefix>_icc.txt`: `NCC` row indices
- `<prefix>_ccc.txt`: `N + 1` column pointers
- `<prefix>_acc.txt`: `NCC` nonzero values

## Directory Structure

```text
cc/
├── CMakeLists.txt      # CMake build & CTest configuration (C, C++, Fortran 90)
├── README.md
├── include/            # Public C and C++ headers (cc_io.h, cc_io.hpp)
├── c/                  # C implementation (cc_io.c)
├── cpp/                # C++ implementation (cc_io.cpp)
├── f90/                # Fortran 90 module implementation (cc_io.f90)
├── matlab/
│   ├── src/            # MATLAB/Octave functions
│   └── tests/          # MATLAB/Octave test scripts
├── tests/              # C, C++, and Fortran 90 test drivers
└── data/               # Shared example matrix files (simple_*.txt)
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/cc -B src/cc/build -G Ninja -DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++ -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/cc/build
ctest --test-dir src/cc/build --output-on-failure
```

### CMake Options

- `CC_IO_BUILD_C` (default `ON`): Build `cc_io_c` (`cc_io::c`)
- `CC_IO_BUILD_CPP` (default `ON`): Build `cc_io_cpp` (`cc_io::cpp`)
- `CC_IO_BUILD_FORTRAN` (default `ON`): Build `cc_io_f90` (`cc_io::f90`)
- `CC_IO_BUILD_TESTS` (default `ON`): Build and register CTest executables

## MATLAB / Octave

Run `matlab/tests/cc_io_test.m` from MATLAB or Octave. It automatically resolves `matlab/src` and `data/simple`.
