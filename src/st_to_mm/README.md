# ST to MM Format Conversion

Conversion routine from Sparse Triplet (ST) to Matrix Market (MM) format in **MATLAB/Octave**.

- **ST**: Sparse Triplet format
- **MM**: Matrix Market format

## Directory Structure

```text
st_to_mm/
├── CMakeLists.txt      # CMake project metadata (MATLAB/Octave-only)
├── README.md
├── matlab/
│   ├── src/            # MATLAB/Octave functions (st_to_mm.m, timestamp.m)
│   └── tests/          # MATLAB/Octave test scripts (st_to_mm_test.m)
└── data/               # Shared example matrix files (st_to_mm_test01.*)
```

## MATLAB / Octave

Run `matlab/tests/st_to_mm_test.m` from MATLAB or Octave. It automatically resolves `matlab/src` and `data/st_to_mm_test01.st`.
