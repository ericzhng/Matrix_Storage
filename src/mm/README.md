# MM (Matrix Market) Matrix I/O

I/O routines for sparse and dense matrices in Matrix Market (MM) format across **C**, **Fortran 77**, and **MATLAB/Octave**.

## Directory Structure

```text
mm/
├── CMakeLists.txt      # CMake build & CTest configuration (C, Fortran)
├── README.md
├── include/            # Public C header (mm_io.h)
├── c/                  # C implementation (mm_io.c)
├── fortran/            # Fortran 77 implementation (mm_io.f)
├── tests/              # C and Fortran test drivers
├── data/               # Shared example matrix files
└── matlab/
    ├── src/            # MATLAB/Octave functions
    └── tests/          # MATLAB/Octave test scripts
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/mm -B src/mm/build -G Ninja -DCMAKE_C_COMPILER=gcc -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/mm/build
ctest --test-dir src/mm/build --output-on-failure
```

### CMake Options

- `MM_IO_BUILD_C` (default `ON`): Build `mm_io_c` (`mm_io::c`)
- `MM_IO_BUILD_FORTRAN` (default `ON`): Build `mm_io_f` (`mm_io::fortran`)
- `MM_IO_BUILD_TESTS` (default `ON`): Build and register CTest executables
