# Classical Matrix Storage Formats

Established formats, introduced before 2020. Newer formats are in [New_Matrix_Storage_Formats.md](New_Matrix_Storage_Formats.md).

**Notation:** `m` rows, `n` columns, `nnz` stored nonzeros. SpMV is sparse matrix-vector multiplication.

**Contents**

1. [Dense and structured formats](#1-dense-and-structured-formats)
2. [Basic sparse formats](#2-basic-sparse-formats)
3. [Block formats](#3-block-formats)
4. [Diagonal and band-like sparse formats](#4-diagonal-and-band-like-sparse-formats)
5. [ELLPACK family and parallel formats](#5-ellpack-family-and-parallel-formats)
6. [Skyline formats](#6-skyline-formats)
7. [File and exchange formats](#7-file-and-exchange-formats)

## 1. Dense and structured formats

### Full (Dense, DNS, GE)
Every element is stored in a 2-D array, or a 1-D array of size `m*n`, in row-major or column-major order. For triangular, symmetric or Hermitian matrices, only one triangle is referenced.

### Packed
Stores one triangle of a triangular, symmetric or Hermitian matrix column by column in a 1-D array of length `n(n+1)/2`.

### Rectangular Full Packed (RFP)
Splits the triangle into two smaller triangles and one rectangle, then fits them into a single rectangular array. It uses as little memory as Packed while allowing Level 3 BLAS kernels.

### General Band (GB, BND)
Stores only the diagonals inside the band, with `kl` below and `ku` above the main diagonal, in a `(kl+ku+1) x n` array. LU factorization with pivoting needs `kl` extra rows for fill-in.

### Triangular and Symmetric Band
The one-sided form of band storage for `k` off-diagonals, using a `(k+1) x n` array.

### Comparison

| Format | Memory (elements) | Pros | Cons | Best for |
|---|---|---|---|---|
| Full | `m*n` | Simple; constant-time access; best optimized kernels | Wastes memory on zeros and symmetry | Dense matrices |
| Packed | `n(n+1)/2` | About half the memory of Full | Mostly Level 2 performance; awkward indexing | Memory-limited symmetric or triangular problems |
| RFP | `n(n+1)/2` | Packed size with Level 3 speed | Eight layout variants; less library support | Large symmetric factorizations |
| General Band | `(kl+ku+1)*n` | Compact; fast band solvers | Wasteful if the band is wide or sparse inside | Narrow-band systems |
| Symmetric or Triangular Band | `(k+1)*n` | Half of general band | Only for these structures | SPD banded systems |

## 2. Basic sparse formats

### Coordinate (COO, Triplet)
Three arrays of length `nnz`: row index, column index and value. Entries may be in any order, and duplicates are usually summed.

### Compressed Sparse Row (CSR, CRS, CR)
Values and column indices are stored row by row. A pointer array of length `m+1` marks where each row starts. A four-array form uses separate start and end pointers, which allows submatrix views.

### Compressed Sparse Column (CSC, CCS, CC)
The column-wise counterpart of CSR: values, row indices and `n+1` column pointers. MATLAB sparse matrices use this layout.

### Modified Sparse Row (MSR)
A CSR variant that stores the main diagonal in its own dense segment and only off-diagonal entries with indices.

### Doubly Compressed Sparse Row or Column (DCSR, DCSC)
CSR or CSC that also skips empty rows or columns, by storing a list of the non-empty ones. It suits hypersparse matrices where `nnz` is smaller than the dimension.

### Linked List (LNK)
Each nonzero is a node holding its value, index and a link to the next entry in the same row or column.

### Dictionary of Keys (DOK) and List of Lists (LIL)
DOK is a hash map from `(row, column)` to value. LIL keeps one list of entries per row. Both are used to build matrices incrementally.

### Comparison

| Format | Index overhead | Pros | Cons | Best for |
|---|---|---|---|---|
| COO | `2*nnz` | Simplest; easy to append | Larger than CSR; slow row or column access | Assembly and exchange |
| CSR | `nnz + m+1` | Compact; fast row access and SpMV; widely supported | Costly insertion; slow column access; load imbalance | General computation |
| CSC | `nnz + n+1` | Fast column access; standard for direct solvers | Slow row access; costly insertion | Factorizations, MATLAB |
| MSR | About `nnz` | Fast diagonal access; saves diagonal indices | Wastes space for zero diagonals; square matrices mainly | Iterative smoothers, preconditioners |
| DCSR / DCSC | `nnz + 2*non-empty` | No cost for empty rows or columns | Extra indirection | Hypersparse and distributed blocks |
| LNK | `2*nnz + heads` | Cheap insertion and deletion | Pointer chasing; poor cache use | Changing sparsity patterns |
| DOK / LIL | High | Easy incremental construction | Large and slow for arithmetic | Building matrices |

## 3. Block formats

### Block Sparse Row (BSR, BCRS)
CSR applied to small dense blocks of a fixed size. One column index is stored per non-empty block, and zeros inside a block are stored explicitly.

### Block Compressed Column (BCCS, BSC)
The column-wise counterpart of BSR.

### Variable Block Row (VBR)
Block storage where block heights and widths may differ. Extra arrays describe the row and column partitions.

### Compressed Sparse Blocks (CSB)
Divides the matrix into large square blocks and stores coordinates local to each block. It supports parallel multiplication by both `A` and its transpose.

### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| BSR | Fewer indices; vectorizable block kernels | Fill-in zeros if blocks do not match the pattern | Finite elements with several unknowns per node |
| BCCS | Same as BSR with column access | Same fill-in problem | Column-oriented block algorithms |
| VBR | Follows natural block structure | Complex indexing; irregular kernels | Mixed-size physics blocks |
| CSB | Balanced `A x` and `A^T x`; small local indices | More complex; block size needs tuning | Multicore CPUs |

## 4. Diagonal and band-like sparse formats

### Diagonal (DIA)
Stores each non-empty diagonal as a column of a 2-D array, plus an offset array giving its distance from the main diagonal.

### Compressed Diagonal Storage (CDS)
Stores a banded matrix as an array of size `n` by (number of diagonals in the band), indexed by row and diagonal offset.

### Stripe Storage
A generalization of CDS (Melhem). A stripe is a set of positions with at most one per row and increasing column index, so it can follow a varying bandwidth.

### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| DIA | No per-element indices; very fast SpMV | Severe padding if nonzeros are off a few diagonals | Finite differences on structured grids |
| CDS | Vector-friendly; simple mapping | Stores zeros inside the band and unused corners | Nearly constant bandwidth |
| Stripe | Less waste with varying bandwidth | Needs indirect gather; rarely supported | Vector machines, irregular bands |

## 5. ELLPACK family and parallel formats

### ELLPACK (ELL, ITPACK)
Each row's nonzeros are shifted left and padded to the longest row length `K`, giving `m x K` value and column arrays.

### Jagged Diagonal Storage (JDS, JAD)
Rows are sorted by decreasing length, then the first entry of every row is stored together, then the second, and so on. Arrays: permutation, values, column indices and pointers to each jagged diagonal.

### Hybrid (HYB)
Stores the regular part of each row in ELL and the overflow of long rows in COO.

### Sliced ELLPACK (SELL) and SELL-C-sigma
SELL cuts the matrix into slices of `C` rows and pads each slice separately. SELL-C-sigma first sorts rows by length within windows of `sigma` rows to reduce padding further.

### CSR5
Extends CSR by partitioning nonzeros into 2-D tiles with small tile descriptors, which gives balanced SIMD processing.

### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| ELL | Regular layout; good on GPUs and vector units | One long row inflates padding for all | Similar row lengths |
| JDS | Long vectors; little padding | Row permutation; gather and scatter | Vector processors |
| HYB | Limits ELL padding | Two kernels; threshold tuning | GPUs with a few long rows |
| SELL-C-sigma | Low padding; one format for CPU and GPU | `C` and `sigma` need tuning; row permutation | Portable high-performance SpMV |
| CSR5 | Handles irregular matrices; keeps CSR value data | Conversion cost; complex kernel | Irregular matrices on many-core hardware |

## 6. Skyline formats

### Skyline (SKS, variable band, profile)
For each row of a triangle, stores everything from the first nonzero to the diagonal, including zeros in between. Only row start pointers are needed.

### Symmetric Skyline (SSK)
Skyline storage of one triangle of a symmetric matrix.

### Nonsymmetric Skyline (NSK)
Stores the lower triangle by rows and the upper triangle by columns.

### Symmetric Sparse Skyline (SSS)
Stores the diagonal separately and the strict lower triangle in CSR.

### Unsymmetric Sparse Skyline (USS)
Stores the diagonal separately, the strict lower triangle in CSR and the strict upper triangle in CSC.

### Comparison

| Format | Pros | Cons | Best for |
|---|---|---|---|
| SKS / SSK | No column indices; LU or Cholesky fill stays inside the profile without pivoting | Stores zeros; depends on good ordering | Direct solvers for SPD systems |
| NSK | Handles unsymmetric profiles | Two structures to manage | Unsymmetric direct solvers without pivoting |
| SSS | Compact for symmetric sparse matrices | Parallel SpMV has write conflicts | Symmetric iterative solvers |
| USS | Separate access to L, D and U | More arrays | Preconditioners and smoothers |

## 7. File and exchange formats

### Sparse Triplet (ST)
A text file with one `row column value` line per nonzero, using 0-based indices and no header.

### DSP
The same as ST with 1-based indices.

### Matrix Market coordinate and array (MM, `.mtx`)
A text format with a banner giving the type and symmetry, then a size line. Coordinate form lists sparse entries; array form lists dense values column by column.

### Harwell-Boeing (HB)
A fixed-width, Fortran-style text format with a header, column pointers, row indices and values. It also has an unassembled finite element variant and optional right-hand sides.

### Rutherford-Boeing (RB)
The successor to Harwell-Boeing, with supplementary data held in separate files.

### DLAP triad
A header line followed by 1-based triplets, with an optional right-hand side and solution.

### Compressed Column files (CC)
Three text files holding the row indices, column pointers and values of a CSC matrix.

### MATLAB MAT-file
MATLAB's binary container, which can hold sparse and dense matrices.

### Comparison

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

## Choosing a format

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
