# ST and DSP Format Conversions

Conversion utilities between Sparse Triplet (ST, 0-based) and DSP (1-based) sparse matrix formats in **Fortran 90**.

- **ST**: Sparse Triplet format (0-based indexing)
- **DSP**: Sparse Triplet format (1-based indexing)

## Directory Structure

```text
st_and_dsp/
├── CMakeLists.txt      # CMake build & CTest configuration (Fortran 90)
├── README.md
├── f90/                # Fortran 90 CLI programs (dsp_to_st.f90, st_to_dsp.f90)
└── data/               # Shared example matrix files (kershaw.dsp, kershaw.st)
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/st_and_dsp -B src/st_and_dsp/build -G Ninja -DCMAKE_Fortran_COMPILER=gfortran
cmake --build src/st_and_dsp/build
ctest --test-dir src/st_and_dsp/build --output-on-failure
```

### CMake Options

- `ST_AND_DSP_BUILD_FORTRAN` (default `ON`): Build `dsp_to_st` and `st_to_dsp`
- `ST_AND_DSP_BUILD_TESTS` (default `ON`): Register CTest conversion checks
