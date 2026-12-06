# HB and ST Format Conversions

Conversion utilities between Harwell-Boeing (HB) and Sparse Triplet (ST) sparse matrix formats in **Fortran 90**.

- **HB**: Harwell-Boeing format
- **ST**: Sparse Triplet format

## Directory Structure

```text
hb_and_st/
├── CMakeLists.txt      # CMake build & CTest configuration (Fortran 90)
├── README.md
├── f90/                # Fortran 90 CLI programs (hb_to_st.f90, st_to_hb.f90)
└── data/               # Shared example matrix files (5by5*, kershaw*)
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/hb_and_st -B src/hb_and_st/build -G Ninja -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/hb_and_st/build
ctest --test-dir src/hb_and_st/build --output-on-failure
```

### CMake Options

- `HB_AND_ST_BUILD_FORTRAN` (default `ON`): Build `hb_to_st` and `st_to_hb`
- `HB_AND_ST_BUILD_TESTS` (default `ON`): Register CTest conversion checks
