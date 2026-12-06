# CC and ST Format Conversions

Conversion routines between Compressed Column (CC) and Sparse Triplet (ST) sparse matrix formats across **C**, **C++**, **Fortran 90**, and **MATLAB/Octave**.

- **CC**: Compressed Column format (`icc`, `ccc`, `acc`)
- **ST**: Sparse Triplet format (0-based indexing in C/C++, 1-based indexing in Fortran/MATLAB)

## Directory Structure

```text
cc_and_st/
├── CMakeLists.txt      # CMake build & CTest configuration (C, C++, Fortran 90)
├── README.md
├── include/            # Public C and C++ headers (cc_to_st.h, cc_to_st.hpp, st_to_cc.h, st_to_cc.hpp)
├── c/                  # C implementations (cc_to_st.c, st_to_cc.c)
├── cpp/                # C++ implementations (cc_to_st.cpp, st_to_cc.cpp)
├── f90/                # Fortran 90 implementations (cc_to_st.f90, st_to_cc.f90)
├── matlab/
│   ├── src/            # MATLAB/Octave functions
│   └── tests/          # MATLAB/Octave test scripts
├── tests/              # C, C++, and Fortran 90 test drivers
└── data/               # Shared example matrix files (west_*.txt)
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/cc_and_st -B src/cc_and_st/build -G Ninja -DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++ -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/cc_and_st/build
ctest --test-dir src/cc_and_st/build --output-on-failure
```

### CMake Options

- `CC_AND_ST_BUILD_C` (default `ON`): Build `cc_to_st_c` and `st_to_cc_c`
- `CC_AND_ST_BUILD_CPP` (default `ON`): Build `cc_to_st_cpp` and `st_to_cc_cpp`
- `CC_AND_ST_BUILD_FORTRAN` (default `ON`): Build `cc_to_st_f90` and `st_to_cc_f90`
- `CC_AND_ST_BUILD_TESTS` (default `ON`): Build and register CTest executables

## MATLAB / Octave

Run `matlab/tests/cc_to_st_test.m` or `matlab/tests/st_to_cc_test.m` from MATLAB or Octave (from `data/` for `st_to_cc_test` so `west_st.txt` is in the working directory).
