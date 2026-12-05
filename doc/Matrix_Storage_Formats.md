# Matrix Storage Formats and Conversion Paths

Compiled 2026-12-04 from this repository (`README.md`, `src/`, `doc/`, `example/`, `matlab/`) and a web search.

**Status tags**

| Tag | Meaning |
|---|---|
| **Code** | Read/write, conversion or kernel code exists in this repository |
| **Doc** | Described in `doc/` or a readme, with no code here |
| **New** | Found on the web, not in this repository |

"Old" formats are those in sections 1 to 3. "New" formats are in section 4.

## 1. File (exchange) formats

| Format | Name | Layout | Index base | Status | Location |
|---|---|---|---|---|---|
| ST | Sparse Triplet | `i j value` per line, no header, any order | 0 | Code (C, C++, F90, MATLAB) | `src/io-st` |
| DSP | Sparse triplet | `i j value` per line, no header | 1 | Code (converters), HTML note | `src/io-dsp`, `src/trans-st_and_dsp` |
| MM coordinate | Matrix Market, sparse | Banner, size line, `i j value` | 1 | Code (C, F77, MATLAB), PDF | `src/io-mm`, `src/io-mm-official` |
| MM array | Matrix Market, dense | Banner, size line, values column by column | n/a | Code, PDF | same |
| HB | Harwell-Boeing, assembled | Header, column pointers, row indices, values; optional right-hand sides | 1 | Code (C, C++, F90, F77 reader), PDF | `src/io-hb`, `src/io-hb-new` |
| HB elemental | Harwell-Boeing, unassembled finite element | Element pointers, variable lists, element values | 1 | Code (header and structure I/O; marginal support), sample `rse_5.txt` | `src/io-hb` |
| CC files | Compressed Column, three files | `*_icc` (row indices), `*_ccc` (column pointers), `*_acc` (values) | 0 or 1 | Code (C, C++, F90, MATLAB) | `src/io-cc` |
| DLAP | Sparse Linear Algebra Package triad | Header `N NELT ISYM IRHS ISOLN`, triplets, optional RHS and solution | 1 | Code (F90, MATLAB) | `src/io-dlap` |

Matrix Market fields are real, complex, integer or pattern. Symmetry is general, symmetric, skew-symmetric or Hermitian.

## 2. In-memory formats with code

| Format | Name | Arrays | Where |
|---|---|---|---|
| GE | Dense, column-major | `a[m*n]` | `example/test-wathen`, `matlab/src_matlab` |
| GB | LINPACK general band | `a[(2*ml+mu+1)*n]` | `example/test-wathen` |
| ST / COO | Coordinate | `row`, `col`, `a` | `src/io-st`, `src/trans-*`, `example/test-wathen` |
| CC / CCS / CSC | Compressed Sparse Column | `icc[ncc]`, `ccc[n+1]`, `acc[ncc]` | `src/io-cc`, `src/trans-cc_and_st` |
| MSM | MATLAB Sparse Matrix (compressed column internally) | Opaque `sparse` object | `src/trans-st_to_msm` |

## 3. Formats described only in documentation

### 3.1 Dense and structured (`Readme Matrix Storage blas.docx`)

| Format | Use | Layout |
|---|---|---|
| Full | General, triangular, symmetric, Hermitian | 2-D array; only one triangle referenced when structured |
| Packed | Triangular, symmetric, Hermitian | One triangle packed by columns in 1-D |
| Band | Band matrices | `(kl+ku+1) x n`; LU needs `kl` extra rows |
| Triangular / symmetric band | One-sided band | `(k+1) x n` |
| RFP (Rectangular Full Packed) | Triangular, symmetric, Hermitian | Packed size, rectangular, usable with Level 3 BLAS |

### 3.2 Sparse (`Readme Matrix Storage sparse.docx`)

| Format | Name | Key arrays or idea |
|---|---|---|
| CSR / CRS | Compressed Sparse Row | `values`, `columns`, `rowIndex`; also a 4-array form with `pointerB`, `pointerE` |
| CSR upper triangular | MKL direct solver variant | Symmetric matrices keep the upper triangle and every diagonal entry |
| CSC / CCS | Compressed Sparse Column | CSR of the transpose (**Code** exists, see section 2) |
| COO | Coordinate | `values`, `rows`, `columns` (**Code** as ST) |
| MSR | Modified CSR | Listed by name only |
| BSR / BCRS | Block Sparse Row | CSR over dense blocks |
| BCCS | Block Compressed Column | Listed by name only |
| VBR | Variable Block Row | Listed by name only |
| DIA | Diagonal | `values(lval,ndiag)`, `distance` |
| CDS | Compressed Diagonal Storage | `val(1:n,-p:q)` |
| Stripe | Generalized CDS (Melhem) | Strictly increasing "stripes" of positions |
| BND | LINPACK band | See GB in section 2 (**Code**) |
| ELL | Ellpack-Itpack | Rows shifted left and padded; value and column arrays |
| JDS / JAD | Jagged Diagonal | `perm`, `jdiag`, `col_ind`, `jd_ptr` |
| SKS | Skyline / variable band / profile | `values`, `pointers` |
| SSK, NSK | Symmetric and nonsymmetric skyline | Listed by name only |
| SSS, USS | Symmetric and unsymmetric sparse skyline | Listed by name only |
| LNK | Linked list | Listed by name only |
| DNS | Dense | See GE |

### 3.3 Referenced but not implemented

- **CR (Compressed Row):** listed in `src/README.md`; there is no `io-cr` folder or converter.
- **SLAP column format:** DLAP's relative; only the triad file format is implemented here.

## 4. New formats (web)

### 4.1 Recent proposals (2025 to 2026)

"Checked" says how far each entry was verified. Preprints may not be peer reviewed.

| Format | Date | Base | Idea | Checked | Source |
|---|---|---|---|---|---|
| Binsparse | Jun 2025 | Container specification | JSON descriptor plus binary arrays in HDF5, Zarr or NPZ | Abstract and spec | [arXiv:2506.19175](https://arxiv.org/abs/2506.19175), [spec](https://github.com/Binsparse/binsparse-specification) |
| EC-CSR | Jul 2025 | CSR | Block extraction and delta column indices, for sparse LLMs on GPU | Paper | [arXiv:2507.12205](https://arxiv.org/html/2507.12205v1) |
| SRB-ELL | 2025 | ELL | Sorted row blocks, empty rows removed | Search summary only (page refused fetch) | [MDPI](https://www.mdpi.com/2076-3417/15/17/9811) |
| TwELL (Tile-wise ELLPACK) | Mar 2026 | ELL | Sparse packing inside tiled matmul kernels | Abstract; name from search summary | [arXiv:2603.23198](https://arxiv.org/abs/2603.23198), [Sakana AI](https://pub.sakana.ai/sparser-faster-llms/) |
| PackSELL | Apr 2026 | SELL | Delta index and value packed in one word | Search summary only | [arXiv:2604.13433](https://arxiv.org/abs/2604.13433) |
| Three-layer format (unnamed) | Jun 2026 | 2:4 structured plus CSR | Sparse tensor core layer, slot-filling layer, residual layer | Paper | [arXiv:2607.08786](https://arxiv.org/html/2607.08786v1) |
| DB-SpMSpV dual-view blocks | Aug 2026 | 2-D blocks | Block-level CSR and CSC views over one payload | Abstract | [arXiv:2608.16308](https://arxiv.org/abs/2608.16308) |
| HCSR (Hierarchical CSR) | Sep 2026 | CSR | Hierarchical CSR for RISC-V vector SpMV | Abstract | [arXiv:2609.11352](https://arxiv.org/abs/2609.11352) |

The search also named CoD-SELL (2026) and MACKO-SpMV, without enough detail to list them as verified.

MXFP4 and NVFP4 are block-scaled **number** formats, not sparsity layouts, so they are not counted above.

### 4.2 Binsparse predefined formats

| Name | Meaning |
|---|---|
| DVEC, CVEC | Dense vector, compressed (sparse) vector |
| DMATR (alias DMAT), DMATC | Dense matrix by row, by column |
| CSR, CSC | Compressed sparse row, column |
| DCSR, DCSC | Doubly compressed row, column |
| COOR (alias COO), COOC | Coordinate, sorted by row, by column |

### 4.3 Other formats absent from this repository

These are not new. They are listed from general knowledge and were not checked in this search.

| Format | Note |
|---|---|
| Rutherford-Boeing | Successor to Harwell-Boeing. The [SuiteSparse collection](https://sparse.tamu.edu/about) offers it with MM and MAT (this part was checked) |
| MATLAB MAT-file | Also offered by SuiteSparse (checked) |
| HYB | ELL plus COO |
| SELL-C-σ | Sliced ELL with local row sorting |
| CSR5 | Tiled CSR extension |
| CSB | Compressed Sparse Blocks |
| DCSR / DCSC | For hypersparse matrices |

## 5. Conversion paths

### 5.1 Implemented in this repository

```mermaid
graph LR
    DSP <--> ST
    HB --> ST
    ST --> HB
    ST <--> CC
    ST --> MM[MM coordinate]
    ST --> MSM
```

| From | To | Program | Language | Notes |
|---|---|---|---|---|
| DSP | ST | `trans-st_and_dsp/src/dsp_to_st.f90` | F90 | Subtracts 1 from indices |
| ST | DSP | `trans-st_and_dsp/src/st_to_dsp.f90` | F90 | Adds 1 to indices |
| HB | ST | `trans-hb_and_st/src/hb_to_st.f90` | F90 | Expands symmetric storage; pattern values become 1.0; stops on skew-symmetric |
| ST | HB | `trans-hb_and_st/src/st_to_hb.f90` | F90 | Always writes RUA; see limitations |
| ST | CC | `trans-cc_and_st/src/st_to_cc.*` | C, C++, F90, MATLAB | Sorts into column order |
| CC | ST | `trans-cc_and_st/src/cc_to_st.*` | C, C++, F90, MATLAB | Expands column pointers |
| ST | MM | `trans-st_to_mm/src/st_to_mm.m` | MATLAB | Writes `coordinate real general` |
| ST | MSM | `trans-st_to_msm/src/st_to_msm.m` | MATLAB | Rebases to 1, calls `sparse` |

Paths into `src/trans-*` are relative to `src/`.

**Limitations of `st_to_hb.f90`** (from reading the code; not run):

- The column pointer loop assumes no column is empty.
- Values are written with `(10F7.1)`, so precision is lost and large values do not fit.
- Indices use `(16I5)`, which limits them to five digits.
- The pointer card count is computed from `ncol - 1` entries, although `ncol + 1` are written.

### 5.2 Available through MATLAB built-ins or the bundled official MM code

| From | To | How |
|---|---|---|
| MM coordinate | MSM | `io-mm-official/matlab/mmread.m` |
| MM array | Dense | `mmread.m` |
| MSM or dense | MM | `io-mm-official/matlab/mmwrite.m` |
| DSP | MSM | `spconvert(load('file.dsp'))` |
| MSM | Dense, and back | `full`, `sparse` |

### 5.3 Multi-step routes

ST is the hub.

| Route | Steps |
|---|---|
| HB to CC | HB → ST → CC |
| HB to MM | HB → ST → MM |
| DSP to CC, HB, MM or MSM | DSP → ST → target |
| CC to DSP, HB, MM or MSM | CC → ST → target |
| MM to ST | MM → MSM, then export `find` results with indices minus 1 (export step not in the repository) |

### 5.4 Missing paths (proposed, not implemented)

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

## 6. Example data

| Files in `example/matrix-example` | Format |
|---|---|
| `*_st.txt` | ST |
| `bcsstk02.mtx`, `psmigr-mm` | MM coordinate (symmetric, general) |
| `bcsstk02.rsa`, `psmigr_3.rua` | HB (real symmetric, real unsymmetric) |

## 7. Documents searched

| File | Content used |
|---|---|
| `Harwell-Boeing.pdf` | HB assembled and elemental formats |
| `Matrix-Market.pdf` | MM coordinate and array formats |
| `Readme Matrix Storage sparse.docx` | Sparse formats |
| `Readme Matrix Storage blas.docx` | Full, packed, band, RFP |
| `Readme Matrix Direct Solver.docx` | Factorization theory; no extra formats |
| `Notebook.docx` | Short outline; no extra formats |

Only the text of the `.docx` files was extracted, so figures and equations were not reviewed. The PDFs were keyword searched, not read in full.

The BSR example in the sparse document gives slightly different `values` arrays for its 4-array and 3-array forms; check it before using it as test data.
