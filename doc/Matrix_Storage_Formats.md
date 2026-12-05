# Matrix Storage: Repository Coverage and Conversion Paths

Format descriptions and comparisons are in:

- [Classical_Matrix_Storage_Formats.md](Classical_Matrix_Storage_Formats.md)
- [New_Matrix_Storage_Formats.md](New_Matrix_Storage_Formats.md)

This file keeps only what those two do not cover. Compiled 2026-12-04.

## 1. Where formats are implemented

### 1.1 File formats

| Format | Index base | Languages | Location |
|---|---|---|---|
| ST | 0 | C, C++, F90, MATLAB | `src/io-st` |
| DSP | 1 | F90 (converters only), HTML note | `src/io-dsp`, `src/trans-st_and_dsp` |
| Matrix Market | 1 | C, F77, MATLAB | `src/io-mm`, `src/io-mm-official` |
| Harwell-Boeing | 1 | C, C++, F90, F77 reader | `src/io-hb`, `src/io-hb-new` |
| Harwell-Boeing elemental | 1 | Header and structure I/O, marginal support; sample `rse_5.txt` | `src/io-hb` |
| CC files (`*_icc`, `*_ccc`, `*_acc`) | 0 or 1 | C, C++, F90, MATLAB | `src/io-cc` |
| DLAP | 1 | F90, MATLAB | `src/io-dlap` |

### 1.2 In-memory formats

| Format | Arrays | Location |
|---|---|---|
| Dense (GE), column-major | `a[m*n]` | `example/test-wathen`, `matlab/src_matlab` |
| General band (GB) | `a[(2*ml+mu+1)*n]` | `example/test-wathen` |
| Coordinate (ST) | `row`, `col`, `a` | `src/io-st`, `src/trans-*`, `example/test-wathen` |
| Compressed column (CC) | `icc[ncc]`, `ccc[n+1]`, `acc[ncc]` | `src/io-cc`, `src/trans-cc_and_st` |
| MATLAB sparse matrix (MSM) | MATLAB `sparse` object | `src/trans-st_to_msm` |

All other formats in the two documents have no code in this repository.

## 2. Items not covered by the two documents

| Item | Note |
|---|---|
| CSR upper triangular (MKL direct solver variant) | Symmetric matrices keep the upper triangle and every diagonal entry |
| SLAP column format | Related to DLAP; only the triad file format is implemented here |
| MXFP4, NVFP4 | Block-scaled number formats, not sparsity layouts |
| CR (Compressed Row) | Listed in `src/README.md`, but there is no `io-cr` folder or converter |
| Matrix Market field and symmetry types | Fields: real, complex, integer, pattern. Symmetry: general, symmetric, skew-symmetric, Hermitian |
| SuiteSparse downloads | [The collection](https://sparse.tamu.edu/about) offers Matrix Market, Rutherford-Boeing and MAT files |

## 3. Conversion paths

### 3.1 Implemented in this repository

```mermaid
graph LR
    DSP <--> ST
    HB --> ST
    ST --> HB
    ST <--> CC
    ST --> MM[MM coordinate]
    ST --> MSM
```

| From | To | Program (under `src/`) | Language | Notes |
|---|---|---|---|---|
| DSP | ST | `trans-st_and_dsp/src/dsp_to_st.f90` | F90 | Subtracts 1 from indices |
| ST | DSP | `trans-st_and_dsp/src/st_to_dsp.f90` | F90 | Adds 1 to indices |
| HB | ST | `trans-hb_and_st/src/hb_to_st.f90` | F90 | Expands symmetric storage; pattern values become 1.0; stops on skew-symmetric |
| ST | HB | `trans-hb_and_st/src/st_to_hb.f90` | F90 | Always writes RUA; see limitations |
| ST | CC | `trans-cc_and_st/src/st_to_cc.*` | C, C++, F90, MATLAB | Sorts into column order |
| CC | ST | `trans-cc_and_st/src/cc_to_st.*` | C, C++, F90, MATLAB | Expands column pointers |
| ST | MM | `trans-st_to_mm/src/st_to_mm.m` | MATLAB | Writes `coordinate real general` |
| ST | MSM | `trans-st_to_msm/src/st_to_msm.m` | MATLAB | Rebases to 1, calls `sparse` |

**Limitations of `st_to_hb.f90`** (from reading the code; not run):

- The column pointer loop assumes no column is empty.
- Values are written with `(10F7.1)`, so precision is lost and large values do not fit.
- Indices use `(16I5)`, which limits them to five digits.
- The pointer card count is computed from `ncol - 1` entries, although `ncol + 1` are written.

### 3.2 Available through MATLAB built-ins or the bundled official MM code

| From | To | How |
|---|---|---|
| MM coordinate | MSM | `src/io-mm-official/matlab/mmread.m` |
| MM array | Dense | `mmread.m` |
| MSM or dense | MM | `src/io-mm-official/matlab/mmwrite.m` |
| DSP | MSM | `spconvert(load('file.dsp'))` |
| MSM | Dense, and back | `full`, `sparse` |

### 3.3 Multi-step routes

ST is the hub.

| Route | Steps |
|---|---|
| HB to CC | HB → ST → CC |
| HB to MM | HB → ST → MM |
| DSP to CC, HB, MM or MSM | DSP → ST → target |
| CC to DSP, HB, MM or MSM | CC → ST → target |
| MM to ST | MM → MSM, then export `find` results with indices minus 1 (export step not in the repository) |

### 3.4 Missing paths (proposed, not implemented)

```mermaid
graph LR
    MM -.-> ST
    DLAP -.-> ST
    ST -.-> CSR
    CSR -.-> CSC
    CSR -.-> MSR
    CSR -.-> BSR
    CSR -.-> ELL
    CSR -.-> JDS
    CSR -.-> DIA
    CSR -.-> SKS
    ELL -.-> SELL
    SELL -.-> PackSELL
    CSR -.-> Binsparse
    ST -.-> Dense
    Dense -.-> Band
    Dense -.-> Packed
    Packed -.-> RFP
```

| Path | Method | Priority |
|---|---|---|
| MM → ST | Read with `mm_io`, expand symmetry, subtract 1 | High: the examples include `.mtx` files |
| DLAP ↔ ST | Skip header, shift indices, expand symmetry | High: simple |
| ST ↔ CSR | Sort by row then column, build row pointers | High: closes the CR gap |
| CSR ↔ CSC | Transpose the index structure | High |
| CSR → BSR, ELL, JDS, DIA, SKS, MSR | Regroup or pad; check fill ratio first | Medium |
| ELL → SELL → PackSELL | Slice rows, then delta-encode indices | Low |
| CSR or COO → Binsparse | Write descriptor and arrays | Medium |
| Full → Packed, RFP, Band | LAPACK `?trttp`, `?trttf`, manual band copy; `?tpttf` for Packed → RFP | Low |

For EC-CSR, HCSR and the three-layer format, the sources read do not give a complete conversion recipe from COO or CSR.

## 4. Example data

| Files in `example/matrix-example` | Format |
|---|---|
| `*_st.txt` | ST |
| `bcsstk02.mtx`, `psmigr-mm` | MM coordinate (symmetric, general) |
| `bcsstk02.rsa`, `psmigr_3.rua` | HB (real symmetric, real unsymmetric) |

## 5. Documents searched

| File | Content used |
|---|---|
| `doc/Harwell-Boeing.pdf` | HB assembled and elemental formats |
| `doc/Matrix-Market.pdf` | MM coordinate and array formats |
| `doc/Readme Matrix Storage sparse.docx` | Sparse formats |
| `doc/Readme Matrix Storage blas.docx` | Full, packed, band, RFP |
| `doc/Readme Matrix Direct Solver.docx` | Factorization theory; no extra formats |
| `doc/Notebook.docx` | Short outline; no extra formats |

Only the text of the `.docx` files was extracted, so figures and equations were not reviewed. The PDFs were keyword searched, not read in full.

The BSR example in the sparse document gives slightly different `values` arrays for its 4-array and 3-array forms; check it before using it as test data.
