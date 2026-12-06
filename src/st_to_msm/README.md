# ST to MSM Format Conversion

Conversion routine from Sparse Triplet (ST) to MATLAB Sparse Matrix (MSM) in **MATLAB/Octave**.

- **ST**: Sparse Triplet format
- **MSM**: MATLAB `sparse` matrix object

## Directory Structure

```text
st_to_msm/
├── CMakeLists.txt      # CMake project metadata (MATLAB/Octave-only)
├── README.md
├── matlab/
│   ├── src/            # MATLAB/Octave functions (st_to_msm.m, st_data_read.m, ...)
│   └── tests/          # MATLAB/Octave test scripts (st_to_msm_test.m)
└── data/               # Shared example matrix files (st_to_msm_test01.st)
```

## MATLAB / Octave

Run `matlab/tests/st_to_msm_test.m` from MATLAB or Octave. It automatically resolves `matlab/src` and `data/st_to_msm_test01.st`.
