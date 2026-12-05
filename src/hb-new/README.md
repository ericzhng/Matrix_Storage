# HB-New (Patched C++ Harwell-Boeing Matrix I/O)

Patched C++ implementation of Harwell-Boeing (HB) sparse matrix I/O wrapped in `namespace hb_io`, with an optional Octave C++ binding (`octave/hb_io_oct.cpp`).

## Directory Structure

```text
hb-new/
├── CMakeLists.txt      # CMake build & CTest configuration (C++)
├── README.md
├── include/            # Public C++ headers (hb_io.hpp, hb_file.hpp)
├── cpp/                # C++ implementation (hb_io.cpp) and original patch (hb_io.patch)
├── octave/             # Octave C++ binding (hb_io_oct.cpp)
├── tests/              # C++ test driver (test_hb_io.cpp)
├── data/               # Example HB matrix files (rua_32.txt, rse_5.txt)
└── docs/               # Reference HTML doc (hb_io_new.html)
```

## Build & Test (CMake + CTest)

```powershell
cmake -S src/hb-new -B src/hb-new/build -G Ninja -DCMAKE_CXX_COMPILER=g++
cmake --build src/hb-new/build
ctest --test-dir src/hb-new/build --output-on-failure
```

## Comparison with `src/hb`

| Aspect | `src/hb` | `src/hb-new` |
| :--- | :--- | :--- |
| **Languages** | C, C++, Fortran 90, legacy Fortran 77, MATLAB | C++ only (+ `octave/hb_io_oct.cpp` for GNU Octave) |
| **C++ Namespace** | Global namespace (`hb_io.hpp` / `hb_io.cpp`) | Wrapped in `namespace hb_io` (`hb_io.hpp` / `hb_io.cpp`) |
| **Error Handling** | `std::cerr` + `exit(1)` on parse/type errors | Patched (`hb_io.patch`) to throw `std::runtime_error` in places |
| **Extra Headers** | `hb_io.h`, `hb_io.hpp` | `hb_io.hpp` plus `hb_file.hpp` (global HB data holder) |
| **Sample Data** | `rua_32.txt`, `rse_5.txt`, plus `data/samples/` | `rua_32.txt`, `rse_5.txt` |
