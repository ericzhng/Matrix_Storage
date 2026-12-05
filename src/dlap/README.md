# DLAP Matrix I/O

I/O routines for sparse matrices in DLAP format across **Fortran 90** and **MATLAB/Octave**.

## Directory Structure

```text
dlap/
├── CMakeLists.txt      # CMake build & CTest configuration (Fortran 90)
├── README.md
├── f90/                # Fortran 90 module implementation (dlap_io.f90)
├── tests/              # Fortran 90 test driver
├── data/               # Shared example matrix files (a5by5.dlap, a5by5_sym.dlap)
├── docs/               # DLAP format reference HTML doc
└── matlab/
    ├── src/            # MATLAB/Octave functions
    └── tests/          # MATLAB/Octave test scripts
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/dlap -B src/dlap/build -G Ninja -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/dlap/build
ctest --test-dir src/dlap/build --output-on-failure
```
