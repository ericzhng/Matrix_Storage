# MM-Official (NIST Matrix Market I/O)

Official NIST Matrix Market (v2.0) I/O routines for **C**, **Fortran 77**, and **MATLAB**.

## Directory Structure

```text
mm-official/
├── CMakeLists.txt      # CMake build & CTest configuration (C, Fortran 77)
├── README.md
├── include/            # Public C header (mmio.h)
├── c/                  # C implementation (mmio.c)
├── fortran/            # Fortran 77 implementation (mmio.f)
├── tests/              # C and Fortran example/test drivers
├── data/               # Example matrix file (matrix_data.txt)
└── matlab/src/         # Official NIST MATLAB scripts (mminfo.m, mmread.m, mmwrite.m, gettok.m)
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/mm-official -B src/mm-official/build -G Ninja -DCMAKE_C_COMPILER=gcc -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/mm-official/build
ctest --test-dir src/mm-official/build --output-on-failure
```
