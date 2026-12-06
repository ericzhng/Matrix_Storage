# Matrix Storage Formats

A reference guide to classical and modern matrix storage formats, alongside repository coverage, conversion paths, and miscellaneous notes.

## Contents

- [Part I: Classical Matrix Storage Formats](#part-i-classical-matrix-storage-formats)
  - [1. Dense and structured formats](#1-dense-and-structured-formats)
  - [2. Basic sparse formats](#2-basic-sparse-formats)
  - [3. Block formats](#3-block-formats)
  - [4. Diagonal and band-like sparse formats](#4-diagonal-and-band-like-sparse-formats)
  - [5. ELLPACK family and parallel formats](#5-ellpack-family-and-parallel-formats)
  - [6. Skyline formats](#6-skyline-formats)
  - [7. File and exchange formats](#7-file-and-exchange-formats)
  - [Choosing a classical format](#choosing-a-classical-format)
- [Part II: Modern Matrix Storage Formats](#part-ii-modern-matrix-storage-formats)
  - [1. General-purpose SpMV formats](#1-general-purpose-spmv-formats)
  - [2. Formats for sparse neural network and LLM weights](#2-formats-for-sparse-neural-network-and-llm-weights)
  - [3. Sparse input vector format](#3-sparse-input-vector-format)
  - [4. Interchange format](#4-interchange-format)
  - [5. Overall comparison](#5-overall-comparison)
  - [6. Which to consider](#6-which-to-consider)
- [Part III: Repository Coverage, Conversion Paths & Miscellaneous](#part-iii-repository-coverage-conversion-paths--miscellaneous)
  - [1. Where formats are implemented](#1-where-formats-are-implemented)
  - [2. Miscellaneous items & notes](#2-miscellaneous-items--notes)
  - [3. Conversion paths](#3-conversion-paths)
  - [4. Example data](#4-example-data)
  - [5. Documents searched](#5-documents-searched)

---

## Part I: Classical Matrix Storage Formats

Established formats, introduced before 2020. Newer formats are in [Part II: Modern Matrix Storage Formats](#part-ii-modern-matrix-storage-formats).

**Notation:** `m` rows, `n` columns, `nnz` stored nonzeros. SpMV is sparse matrix-vector multiplication.

### 1. Dense and structured formats

#### Full (Dense, DNS, GE)
Every element is stored in a 2-D array, or a 1-D array of size `m*n`, in row-major or column-major order. For triangular, symmetric or Hermitian matrices, only one triangle is referenced.

#### Packed
Stores one triangle of a triangular, symmetric or Hermitian matrix column by column in a 1-D array of length `n(n+1)/2`.

#### Rectangular Full Packed (RFP)
Splits the triangle into two smaller triangles and one rectangle, then fits them into a single rectangular array. It uses as little memory as Packed while allowing Level 3 BLAS kernels.

#### General Band (GB, BND)
Stores only the diagonals inside the band, with `kl` below and `ku` above the main diagonal, in a `(kl+ku+1) x n` array. LU factorization with pivoting needs `kl` extra rows for fill-in.

#### Triangular and Symmetric Band
The one-sided form of band storage for `k` off-diagonals, using a `(k+1) x n` array.

#### Comparison

| Format | Memory (elements) | Pros | Cons | Best for |
|---|---|---|---|---|
| Full | `m*n` | Simple; constant-time access; best optimized kernels | Wastes memory on zeros and symmetry | Dense matrices |
| Packed | `n(n+1)/2` | About half the memory of Full | Mostly Level 2 performance; awkward indexing | Memory-limited symmetric or triangular problems |
| RFP | `n(n+1)/2` | Packed size with Level 3 speed | Eight layout variants; less library support | Large symmetric factorizations |
| General Band | `(kl+ku+1)*n` | Compact; fast band solvers | Wasteful if the band is wide or sparse inside | Narrow-band systems |
| Symmetric or Triangular Band | `(k+1)*n` | Half of general band | Only for these structures | SPD banded systems |

### 2. Basic sparse formats

#### Coordinate (COO, Triplet)
Three arrays of length `nnz`: row index, column index and value. Entries may be in any order, and duplicates are usually summed.

#### Compressed Sparse Row (CSR, CRS, CR)
Values and column indices are stored row by row. A pointer array of length `m+1` marks where each row starts. A four-array form uses separate start and end pointers, which allows submatrix views.

#### Compressed Sparse Column (CSC, CCS, CC)
The column-wise counterpart of CSR: values, row indices and `n+1` column pointers. MATLAB sparse matrices use this layout.

#### Modified Sparse Row (MSR)
A CSR variant that stores the main diagonal in its own dense segment and only off-diagonal entries with indices.

#### Doubly Compressed Sparse Row or Column (DCSR, DCSC)
CSR or CSC that also skips empty rows or columns, by storing a list of the non-empty ones. It suits hypersparse matrices where `nnz` is smaller than the dimension.

#### Linked List (LNK)
Each nonzero is a node holding its value, index and a link to the next entry in the same row or column.

#### Dictionary of Keys (DOK) and List of Lists (LIL)
DOK is a hash map from `(row, column)` to value. LIL keeps one list of entries per row. Both are used to build matrices incrementally.

#### Comparison

| Format | Index overhead | Pros | Cons | Best for |
|---|---|---|---|---|
| COO | `2*nnz` | Simplest; easy to append | Larger than CSR; slow row or column access | Assembly and exchange |
| CSR | `nnz + m+1` | Compact; fast row access and SpMV; widely supported | Costly insertion; slow column access; load imbalance | General computation |
| CSC | `nnz + n+1` | Fast column access; standard for direct solvers | Slow row access; costly insertion | Factorizations, MATLAB |
| MSR | About `nnz` | Fast diagonal access; saves diagonal indices | Wastes space for zero diagonals; square matrices mainly | Iterative smoothers, preconditioners |
| DCSR / DCSC | `nnz + 2*non-empty` | No cost for empty rows or columns | Extra indirection | Hypersparse and distributed blocks |
| LNK | `2*nnz + heads` | Cheap insertion and deletion | Pointer chasing; poor cache use | Changing sparsity patterns |
| DOK / LIL | High | Easy incremental construction | Large and slow for arithmetic | Building matrices |

### 3. Block formats

#### Block Sparse Row (BSR, BCRS)
CSR applied to small dense blocks of a fixed size. One column index is stored per non-empty block, and zeros inside a block are stored explicitly.

#### Block Compressed Column (BCCS, BSC)
The column-wise counterpart of BSR.

#### Variable Block Row (VBR)
Block storage where block heights and widths may differ. Extra arrays describe the row and column partitions.

#### Compressed Sparse Blocks (CSB)
Divides the matrix into large square blocks and stores coordinates local to each block. It supports parallel multiplication by both `A` and its transpose.

#### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| BSR | Fewer indices; vectorizable block kernels | Fill-in zeros if blocks do not match the pattern | Finite elements with several unknowns per node |
| BCCS | Same as BSR with column access | Same fill-in problem | Column-oriented block algorithms |
| VBR | Follows natural block structure | Complex indexing; irregular kernels | Mixed-size physics blocks |
| CSB | Balanced `A x` and `A^T x`; small local indices | More complex; block size needs tuning | Multicore CPUs |

### 4. Diagonal and band-like sparse formats

#### Diagonal (DIA)
Stores each non-empty diagonal as a column of a 2-D array, plus an offset array giving its distance from the main diagonal.

#### Compressed Diagonal Storage (CDS)
Stores a banded matrix as an array of size `n` by (number of diagonals in the band), indexed by row and diagonal offset.

#### Stripe Storage
A generalization of CDS (Melhem). A stripe is a set of positions with at most one per row and increasing column index, so it can follow a varying bandwidth.

#### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| DIA | No per-element indices; very fast SpMV | Severe padding if nonzeros are off a few diagonals | Finite differences on structured grids |
| CDS | Vector-friendly; simple mapping | Stores zeros inside the band and unused corners | Nearly constant bandwidth |
| Stripe | Less waste with varying bandwidth | Needs indirect gather; rarely supported | Vector machines, irregular bands |

### 5. ELLPACK family and parallel formats

#### ELLPACK (ELL, ITPACK)
Each row's nonzeros are shifted left and padded to the longest row length `K`, giving `m x K` value and column arrays.

#### Jagged Diagonal Storage (JDS, JAD)
Rows are sorted by decreasing length, then the first entry of every row is stored together, then the second, and so on. Arrays: permutation, values, column indices and pointers to each jagged diagonal.

#### Hybrid (HYB)
Stores the regular part of each row in ELL and the overflow of long rows in COO.

#### Sliced ELLPACK (SELL) and SELL-C-sigma
SELL cuts the matrix into slices of `C` rows and pads each slice separately. SELL-C-sigma first sorts rows by length within windows of `sigma` rows to reduce padding further.

#### CSR5
Extends CSR by partitioning nonzeros into 2-D tiles with small tile descriptors, which gives balanced SIMD processing.

#### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| ELL | Regular layout; good on GPUs and vector units | One long row inflates padding for all | Similar row lengths |
| JDS | Long vectors; little padding | Row permutation; gather and scatter | Vector processors |
| HYB | Limits ELL padding | Two kernels; threshold tuning | GPUs with a few long rows |
| SELL-C-sigma | Low padding; one format for CPU and GPU | `C` and `sigma` need tuning; row permutation | Portable high-performance SpMV |
| CSR5 | Handles irregular matrices; keeps CSR value data | Conversion cost; complex kernel | Irregular matrices on many-core hardware |

### 6. Skyline formats

#### Skyline (SKS, variable band, profile)
For each row of a triangle, stores everything from the first nonzero to the diagonal, including zeros in between. Only row start pointers are needed.

#### Symmetric Skyline (SSK)
Skyline storage of one triangle of a symmetric matrix.

#### Nonsymmetric Skyline (NSK)
Stores the lower triangle by rows and the upper triangle by columns.

#### Symmetric Sparse Skyline (SSS)
Stores the diagonal separately and the strict lower triangle in CSR.

#### Unsymmetric Sparse Skyline (USS)
Stores the diagonal separately, the strict lower triangle in CSR and the strict upper triangle in CSC.

#### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| SKS / SSK | No column indices; LU or Cholesky fill stays inside the profile without pivoting | Stores zeros; depends on good ordering | Direct solvers for SPD systems |
| NSK | Handles unsymmetric profiles | Two structures to manage | Unsymmetric direct solvers without pivoting |
| SSS | Compact for symmetric sparse matrices | Parallel SpMV has write conflicts | Symmetric iterative solvers |
| USS | Separate access to L, D and U | More arrays | Preconditioners and smoothers |

### 7. File and exchange formats

#### Sparse Triplet (ST)
A text file with one `row column value` line per nonzero, using 0-based indices and no header.

#### DSP
The same as ST with 1-based indices.

#### Matrix Market coordinate and array (MM, `.mtx`)
A text format with a banner giving the type and symmetry, then a size line. Coordinate form lists sparse entries; array form lists dense values column by column.

#### Harwell-Boeing (HB)
A fixed-width, Fortran-style text format with a header, column pointers, row indices and values. It also has an unassembled finite element variant and optional right-hand sides.

#### Rutherford-Boeing (RB)
The successor to Harwell-Boeing, with supplementary data held in separate files.

#### DLAP triad
A header line followed by 1-based triplets, with an optional right-hand side and solution.

#### Compressed Column files (CC)
Three text files holding the row indices, column pointers and values of a CSC matrix.

#### MATLAB MAT-file
MATLAB's binary container, which can hold sparse and dense matrices.

#### Comparison

| Format | Pros | Cons |
|---|---|---|
| ST | Trivial to read and write | No header; size and symmetry must be inferred |
| DSP | Loads directly into MATLAB | Same limits as ST |
| MM | Widely supported; self-describing; handles symmetry | Large text files; slow parsing |
| HB | Compact column form; many legacy test matrices | Rigid Fortran layout; hard to parse |
| RB | Cleaner than HB; used by SuiteSparse | Less tool support than MM |
| DLAP | Holds a whole linear system | Niche; fixed field widths limit size and precision |
| CC files | Maps directly to CSC arrays | Three files to keep together; no metadata |
| MAT | Binary and fast; keeps metadata | Tied to the MATLAB ecosystem |

### Choosing a classical format

| Situation | Suggested format |
|---|---|
| Assembling a matrix | COO, DOK or LIL, then compress |
| General SpMV on CPU | CSR |
| Sparse direct solver | CSC or CSR |
| Small dense blocks | BSR |
| Structured grid stencil | DIA |
| GPU with regular rows | ELL or SELL-C-sigma |
| GPU with irregular rows | HYB, SELL-C-sigma or CSR5 |
| Sharing a matrix | Matrix Market |

Performance depends on the matrix and hardware, so benchmark before committing to a format.

---

## Part II: Modern Matrix Storage Formats

Formats introduced from 2020 onwards, as of December 2026. This is a selection found by web search, not a complete survey. Established formats are in [Part I: Classical Matrix Storage Formats](#part-i-classical-matrix-storage-formats).

**Reading the figures:** performance numbers are the authors' own, measured on different hardware, matrices and baselines. They cannot be compared across formats.

**Evidence level**

| Level | Meaning |
|---|---|
| A | Paper text read |
| B | Abstract or search summary only |
| C | General knowledge, not checked against a source |

### 1. General-purpose SpMV formats

#### HCSR (Hierarchical CSR), 2026, evidence A
Splits the matrix into fixed-size blocks and stores each non-empty block as CSR or COO, depending on how full it is. Values and column indices are shared arrays, with extra block offset and type arrays. It targets RISC-V vector processors.
Source: [arXiv:2609.11352](https://arxiv.org/html/2609.11352v2)

#### PackSELL, 2026, evidence A
Builds on SELL-C-sigma. Column indices are stored as differences from the previous nonzero, and each difference is packed with its value into one 32-bit word. The split between index bits and value bits is adjustable. It targets GPUs.
Source: [arXiv:2604.13433](https://arxiv.org/html/2604.13433)

#### SRB-ELL, 2025, evidence B
Groups rows into blocks, sorts them by length and removes empty rows to reduce ELL padding. It targets vector architectures with on-chip scratchpad memory.
Source: [Applied Sciences 15(17)](https://www.mdpi.com/2076-3417/15/17/9811)

#### CoD-SELL, 2026, evidence B
A SELL-based GPU format that compresses nonzero location information using a dictionary. No primary source was located, so details are unconfirmed.

#### Comparison

| Format | Pros | Cons |
|---|---|---|
| HCSR | Better locality for the input vector; reported 13% to 36% average gain over the best CSR on 8 cores | Block size must be tuned; COO blocks run scalar code; tested on RISC-V only |
| PackSELL | Smaller memory footprint; flexible reduced precision; up to 1.63x over the cuSPARSE SELL kernel | Fewer value bits lose accuracy; weak on scattered or small matrices; keeps SELL padding problem; one GPU tested |
| SRB-ELL | Less padding than ELL | Aimed at specific hardware; not verified in detail |
| CoD-SELL | Intended to reduce index storage | Not enough information to assess |

### 2. Formats for sparse neural network and LLM weights

#### 2:4 Semi-Structured Sparsity, 2021, evidence C
In every group of four values, two are zero. Only the two remaining values and a 2-bit position for each are stored, and NVIDIA tensor cores (Ampere and later) process them directly.

#### EC-CSR, 2025, evidence A
Extracts blocks of rows that share columns, then stores column indices as 4-bit or 8-bit differences from a base index. Values are rearranged for efficient GPU memory access.
Source: [arXiv:2507.12205](https://arxiv.org/html/2507.12205v1)

#### MACKO, 2025, evidence B
A GPU format and kernel for pruned LLM weights with 30% to 90% unstructured sparsity, needing no tensor cores.
Source: [arXiv:2511.13061](https://arxiv.org/abs/2511.13061), [code](https://github.com/vlejd/macko_spmv)

#### TwELL (Tile-wise ELLPACK), 2026, evidence A
Splits columns into tiles and applies ELL packing inside each tile, with values, indices and per-tile counts. The format can be produced at the end of a tiled matrix multiplication, avoiding a separate conversion step.
Source: [arXiv:2603.23198](https://arxiv.org/html/2603.23198v2)

#### Three-Layer Format (unnamed), 2026, evidence A
Layer 1 holds a 2:4 structured part for tensor cores. Layer 2 places surplus nonzeros into unused slots, located by 4-bit distances. Layer 3 keeps the small remainder in CSR.
Source: [arXiv:2607.08786](https://arxiv.org/html/2607.08786v1)

#### Comparison

| Format | Sparsity type | Pros | Cons |
|---|---|---|---|
| 2:4 | Fixed pattern | Hardware acceleration; very small index cost | Forces exactly 50% pattern; pruning can reduce model accuracy |
| EC-CSR | Moderate (70% to 90% tested) | 34% to 39% smaller than CSR at FP32 with 8-bit differences | Preprocessing cost; 4-bit version pads heavily at 90% sparsity |
| MACKO | Unstructured (30% to 90%) | No tensor cores or precomputation; 1.5x memory saving at 50% sparsity | Only the abstract was read, so limitations are unknown |
| TwELL | Activations with few nonzeros per tile | Cheap to build on the fly; fused kernels | Needs a small known maximum per tile; possible overflow; NVIDIA Hopper focus |
| Three-layer | Unstructured, about 50% to 70% | Beats dense multiplication at 50% sparsity; lower peak memory | Needs tensor cores and high-bandwidth memory; no gain over a rival at high sparsity; conversion cost |

### 3. Sparse input vector format

#### Dual-View Blocked Storage (DB-SpMSpV), 2026, evidence A
Uses 16 x 16 blocks with both block-level CSR and CSC indexes over one shared copy of the data. Each block is stored as COO, dense or a compressed form according to its contents. The paper names the framework, not the format.
Source: [arXiv:2608.16308](https://arxiv.org/html/2608.16308)

| Pros | Cons |
|---|---|
| Supports row-driven and column-driven traversal without duplicating data; about 61% less memory than keeping CSR and CSC | Built for sparse input vectors; plain SpMV may be better for dense ones; runtime selection overhead; two GPUs tested |

### 4. Interchange format

#### Binsparse, 2025, evidence A
A specification for storing sparse matrices and tensors in binary. A JSON descriptor records the format, shape and data types, and the arrays are held in HDF5, Zarr or NPZ containers. It is a container standard, not a new compute layout.

Predefined layouts: DVEC, CVEC, DMATR, DMATC, CSR, CSC, DCSR, DCSC, COOR and COOC. Custom layouts can be described level by level.

Source: [arXiv:2506.19175](https://arxiv.org/html/2506.19175), [specification](https://github.com/Binsparse/binsparse-specification)

| Pros | Cons |
|---|---|
| Much faster reads than Matrix Market (26.5x average for warm-cache CSR); smaller files; portable across languages | Not human readable; compression slows reads and writes; distributed writing is still future work; adoption still growing |

### 5. Overall comparison

| Format | Year | Base | Target | Maturity | Evidence |
|---|---|---|---|---|---|
| 2:4 | 2021 | Structured sparsity | NVIDIA tensor cores | Hardware supported | C |
| EC-CSR | 2025 | CSR | GPU, LLM inference | Research | A |
| Binsparse | 2025 | CSR, CSC, COO and others | File exchange | Draft specification with reference code | A |
| SRB-ELL | 2025 | ELL | Vector hardware | Research | B |
| MACKO | 2025 | Not confirmed | GPU, LLM | Research, code released | B |
| TwELL | 2026 | ELL | GPU, LLM training and inference | Research | A |
| PackSELL | 2026 | SELL-C-sigma | GPU SpMV and solvers | Research | A |
| CoD-SELL | 2026 | SELL | GPU SpMV | Research | B |
| Three-layer | 2026 | 2:4 and CSR | GPU, LLM inference | Research | A |
| DB-SpMSpV blocks | 2026 | Blocked CSR and CSC | GPU, graphs and LLM | Research | A |
| HCSR | 2026 | CSR | RISC-V CPU | Research | A |

### 6. Which to consider

| Need | Candidate |
|---|---|
| Fast, portable matrix files | Binsparse |
| Reduced-precision GPU solvers | PackSELL |
| SpMV on RISC-V | HCSR |
| Pruned LLM weights on GPU | 2:4, MACKO, EC-CSR or the three-layer format, depending on sparsity |
| Sparse vectors or graph traversal | DB-SpMSpV blocks |

Most of these are research proposals, many of them preprints. Benchmark against CSR or SELL-C-sigma before adopting one.

---

## Part III: Repository Coverage, Conversion Paths & Miscellaneous

Repository coverage and conversion paths compiled 2026-12-04.

### 1. Where formats are implemented

#### 1.1 File formats

| Format | Index base | Languages | Location |
|---|---|---|---|
| ST | 0 | C, C++, F90, MATLAB | `src/io-st` |
| DSP | 1 | F90 (converters only), HTML note | `src/io-dsp`, `src/st_and_dsp` |
| Matrix Market | 1 | C, F77, MATLAB | `src/io-mm`, `src/io-mm-official` |
| Harwell-Boeing | 1 | C, C++, F90, F77 reader | `src/io-hb`, `src/io-hb-new` |
| Harwell-Boeing elemental | 1 | Header and structure I/O, marginal support; sample `rse_5.txt` | `src/io-hb` |
| CC files (`*_icc`, `*_ccc`, `*_acc`) | 0 or 1 | C, C++, F90, MATLAB | `src/io-cc` |
| DLAP | 1 | F90, MATLAB | `src/io-dlap` |

#### 1.2 In-memory formats

| Format | Arrays | Location |
|---|---|---|
| Dense (GE), column-major | `a[m*n]` | `example/test-wathen`, `matlab/src` |
| General band (GB) | `a[(2*ml+mu+1)*n]` | `example/test-wathen` |
| Coordinate (ST) | `row`, `col`, `a` | `src/io-st`, `src/cc_and_st`, `src/hb_and_st`, `src/st_and_dsp`, `src/st_to_mm`, `src/st_to_msm`, `example/test-wathen` |
| Compressed column (CC) | `icc[ncc]`, `ccc[n+1]`, `acc[ncc]` | `src/io-cc`, `src/cc_and_st` |
| MATLAB sparse matrix (MSM) | MATLAB `sparse` object | `src/st_to_msm` |

All other formats in Parts I and II have no code in this repository.

### 2. Miscellaneous items & notes

| Item | Note |
|---|---|
| CSR in Stan | Sparse matrices are represented in Stan using compressed row storage (CSR). |
| CSR upper triangular (MKL direct solver variant) | Symmetric matrices keep the upper triangle and every diagonal entry |
| SLAP column format | Related to DLAP; only the triad file format is implemented here |
| MXFP4, NVFP4 | Block-scaled number formats, not sparsity layouts |
| CR (Compressed Row) | Listed in `src/README.md`, but there is no `io-cr` folder or converter |
| Matrix Market field and symmetry types | Fields: real, complex, integer, pattern. Symmetry: general, symmetric, skew-symmetric, Hermitian |
| SuiteSparse downloads | [The collection](https://sparse.tamu.edu/about) offers Matrix Market, Rutherford-Boeing and MAT files |

### 3. Conversion paths

#### 3.1 Implemented in this repository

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
| DSP | ST | `st_and_dsp/f90/dsp_to_st.f90` | F90 | Subtracts 1 from indices |
| ST | DSP | `st_and_dsp/f90/st_to_dsp.f90` | F90 | Adds 1 to indices |
| HB | ST | `hb_and_st/f90/hb_to_st.f90` | F90 | Expands symmetric storage; pattern values become 1.0; stops on skew-symmetric |
| ST | HB | `hb_and_st/f90/st_to_hb.f90` | F90 | Always writes RUA; see limitations |
| ST | CC | `cc_and_st/{c,cpp,f90,matlab/src}/st_to_cc.*` | C, C++, F90, MATLAB | Sorts into column order |
| CC | ST | `cc_and_st/{c,cpp,f90,matlab/src}/cc_to_st.*` | C, C++, F90, MATLAB | Expands column pointers |
| ST | MM | `st_to_mm/matlab/src/st_to_mm.m` | MATLAB | Writes `coordinate real general` |
| ST | MSM | `st_to_msm/matlab/src/st_to_msm.m` | MATLAB | Rebases to 1, calls `sparse` |

**Limitations of `st_to_hb.f90`** (from reading the code; not run):

- The column pointer loop assumes no column is empty.
- Values are written with `(10F7.1)`, so precision is lost and large values do not fit.
- Indices use `(16I5)`, which limits them to five digits.
- The pointer card count is computed from `ncol - 1` entries, although `ncol + 1` are written.

#### 3.2 Available through MATLAB built-ins or the bundled official MM code

| From | To | How |
|---|---|---|
| MM coordinate | MSM | `src/io-mm-official/matlab/mmread.m` |
| MM array | Dense | `mmread.m` |
| MSM or dense | MM | `src/io-mm-official/matlab/mmwrite.m` |
| DSP | MSM | `spconvert(load('file.dsp'))` |
| MSM | Dense, and back | `full`, `sparse` |

#### 3.3 Multi-step routes

ST is the hub.

| Route | Steps |
|---|---|
| HB to CC | HB → ST → CC |
| HB to MM | HB → ST → MM |
| DSP to CC, HB, MM or MSM | DSP → ST → target |
| CC to DSP, HB, MM or MSM | CC → ST → target |
| MM to ST | MM → MSM, then export `find` results with indices minus 1 (export step not in the repository) |

#### 3.4 Missing paths (proposed, not implemented)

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

### 4. Example data

| Files in `example/matrix-example` | Format |
|---|---|
| `*_st.txt` | ST |
| `bcsstk02.mtx`, `psmigr-mm` | MM coordinate (symmetric, general) |
| `bcsstk02.rsa`, `psmigr_3.rua` | HB (real symmetric, real unsymmetric) |

### 5. Documents searched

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
