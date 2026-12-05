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

## Comparison with `src/mm`

| Aspect | `src/mm` (John Burkardt's `mm_io`) | `src/mm-official` (Official NIST `mmio`) |
| :--- | :--- | :--- |
| **Origin** | John Burkardt's extended/refactored version of the NIST routines | Original official NIST Matrix Market v2.0 distribution |
| **C API** | `mm_io.h` / `mm_io.c` — includes NIST functions plus extra wrappers and `timestamp()` | `mmio.h` / `mmio.c` — minimal official NIST C API (`mm_read_banner`, `mm_write_banner`, `mm_read_mtx_crd`, etc.) |
| **Fortran 77 API** | `mm_io.f` — Burkardt's modular routines (`mm_header_read`, `mm_file_read`, `mm_file_write`, `mm_values_read`, etc.) | `mmio.f` — original NIST routines (`mminfo`, `mmread`, `mmwrite`) |
| **MATLAB** | 24+ granular functions (`mm_header_read.m`, `mm_file_read.m`, etc.) + 10 test scripts | 4 classic NIST functions (`mminfo.m`, `mmread.m`, `mmwrite.m`, `gettok.m`) |

