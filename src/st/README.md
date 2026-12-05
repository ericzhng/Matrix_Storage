# ST (Sparse Triplet) Matrix I/O

I/O routines for sparse matrices stored in Sparse Triplet (ST) format across **C**, **C++**, **Fortran 90**, and **MATLAB/Octave**.

## Directory Structure

```text
st/
├── CMakeLists.txt      # CMake build & CTest configuration (C, C++, Fortran 90)
├── README.md
├── include/            # Public C and C++ headers (st_io.h, st_io.hpp)
├── c/                  # C implementation (st_io.c)
├── cpp/                # C++ implementation (st_io.cpp)
├── f90/                # Fortran 90 module implementation (st_io.f90)
├── tests/              # C, C++, and Fortran 90 test drivers
├── data/               # Shared example matrix files (kershaw_r8.st)
├── docs/               # ST format reference HTML doc
└── matlab/
    ├── src/            # MATLAB/Octave functions
    └── tests/          # MATLAB/Octave test scripts
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/st -B src/st/build -G Ninja -DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++ -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/st/build
ctest --test-dir src/st/build --output-on-failure
```

### CMake Options

- `ST_IO_BUILD_C` (default `ON`): Build `st_io_c` (`st_io::c`)
- `ST_IO_BUILD_CPP` (default `ON`): Build `st_io_cpp` (`st_io::cpp`)
- `ST_IO_BUILD_FORTRAN` (default `ON`): Build `st_io_f90` (`st_io::f90`)
- `ST_IO_BUILD_TESTS` (default `ON`): Build and register CTest executables
