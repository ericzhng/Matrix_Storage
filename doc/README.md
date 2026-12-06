# Matrix Storage Formats & Direct Solver Reference

Consolidated and reorganized from `doc/Readme Matrix Storage blas.docx`, `doc/Readme Matrix Storage sparse.docx`, and `doc/Readme Matrix Direct Solver.docx`.

## Contents

- [Overview & Abbreviations](#overview--abbreviations)
- [Part I: Dense & Structured Matrix Storage (BLAS / LAPACK)](#part-i-dense--structured-matrix-storage-blas--lapack)
  - [1. Array Layout & Parameter Conventions](#1-array-layout--parameter-conventions)
  - [2. Full Storage](#2-full-storage)
  - [3. Packed Storage](#3-packed-storage)
  - [4. Band Storage](#4-band-storage)
  - [5. Rectangular Full Packed (RFP) Storage](#5-rectangular-full-packed-rfp-storage)
- [Part II: Sparse Matrix Storage Formats](#part-ii-sparse-matrix-storage-formats)
  - [1. Compressed Sparse Row (CSR)](#1-compressed-sparse-row-csr)
  - [2. Compressed Sparse Column (CSC)](#2-compressed-sparse-column-csc)
  - [3. Coordinate (COO) Format](#3-coordinate-coo-format)
  - [4. Block Sparse Row (BSR) Format](#4-block-sparse-row-bsr-format)
  - [5. Diagonal & Band-like Sparse Formats](#5-diagonal--band-like-sparse-formats)
  - [6. Vector & Parallel Formats (ITPACK / JDS)](#6-vector--parallel-formats-itpack--jds)
  - [7. Skyline Storage (SKS)](#7-skyline-storage-sks)
- [Part III: Direct Solver Theory](#part-iii-direct-solver-theory)
  - [1. Triangular Factorizations](#1-triangular-factorizations)
  - [2. Fill-In and Reordering](#2-fill-in-and-reordering)

---

## Overview & Abbreviations

| Abbreviation | Full Name |
|---|---|
| BCCS | Block Compressed Column Storage format |
| BCRS | Block Compressed Row Storage format |
| BND | LINPACK Banded format |
| BSR | Block Sparse Row format |
| CCS | Compressed Column Storage format |
| CDS | Compressed Diagonal Storage format |
| COO | Coordinate format |
| CRS | Compressed Row Storage format |
| CSC | Compressed Sparse Column format |
| CSR | Compressed Sparse Row format |
| DIA | Diagonal format |
| DNS | Dense format |
| ELL | ELLPACK-ITPACK generalized diagonal format |
| JAD / JDS | Jagged Diagonal Storage format |
| LNK | Linked list storage format |
| MSR | Modified Compressed Sparse Row format |
| NSK | Nonsymmetric Skyline format |
| RFP | Rectangular Full Packed format |
| SKS | Skyline Storage format |
| SSK | Symmetric Skyline format |
| SSS | Symmetric Sparse Skyline format |
| USS | Unsymmetric Sparse Skyline format |
| VBR | Variable Block Row format |

---

## Part I: Dense & Structured Matrix Storage (BLAS / LAPACK)

Matrix arguments in BLAS, LAPACK, and Intel® MKL routines can be stored in one- or two-dimensional arrays using four main schemes: **Full**, **Packed**, **Band**, and **Rectangular Full Packed (RFP)**.

### 1. Array Layout & Parameter Conventions

- **Column-Major Ordering:** In Fortran (and standard BLAS/LAPACK), arrays are stored in column-major order—elements of the same column occupy contiguous memory locations.
- **Leading Dimension (`lda`):** A two-dimensional array argument is characterized by its number of rows, number of columns, and leading dimension (`lda`), which specifies the stride (number of storage locations) between consecutive elements in the same row. For full storage, `lda` must be at least as large as the number of rows in the matrix.
- **Triangle Selector (`uplo`):** For symmetric, Hermitian, or triangular matrices, `uplo = 'U'` selects the upper triangle and `uplo = 'L'` selects the lower triangle.
- **Transposition Parameter (`trans`):**
  - `'N'` or `'n'`: normal (no conjugation, no transposition)
  - `'T'` or `'t'`: transpose
  - `'C'` or `'c'`: conjugate transpose
- **LAPACK Array Naming:** Arrays holding packed matrices end in `p` (e.g., `ap`), band matrices end in `b` (e.g., `ab`), and RFP matrices end in `fp` (e.g., `afp`).

### 2. Full Storage

A matrix $A$ is stored in a two-dimensional array `a`, with element $a_{ij}$ stored in `a(i, j)`.

- **Triangular matrices:** Only the elements of the triangle specified by `uplo` are referenced; the remaining elements need not be set.
- **Symmetric or Hermitian matrices:**
  - If `uplo = 'U'`, $a_{ij}$ is stored in `a(i, j)` for $i \le j$.
  - If `uplo = 'L'`, $a_{ij}$ is stored in `a(i, j)` for $j \le i$.

### 3. Packed Storage

Stores only the relevant triangle (specified by `uplo`) of a symmetric, Hermitian, or triangular $n \times n$ matrix, packed column by column into a 1-D array `ap` of length $n(n+1)/2$:

- If `uplo = 'U'`: $a_{ij}$ is stored in `ap(i + j*(j - 1)/2)` for $i \le j$.
- If `uplo = 'L'`: $a_{ij}$ is stored in `ap(i + (2*n - j)*(j - 1)/2)` for $j \le i$.

### 4. Band Storage

An $m \times n$ band matrix with $k_l$ non-zero sub-diagonals and $k_u$ non-zero super-diagonals is stored in a 2-D array `ab` with $k_l + k_u + 1$ rows and $n$ columns. Matrix columns map to array columns, and matrix diagonals map to array rows:

$$a_{ij} \text{ is stored in } \texttt{ab}(k_u + 1 + i - j,\, j) \quad \text{for } \max(1, j - k_u) \le i \le \min(n, j + k_l).$$

Use band storage only when $k_l, k_u \ll n$; otherwise, it is inefficient.

- **LU Factorization Fill-In:** When a general band matrix is passed for LU factorization, $k_l$ additional super-diagonals must be allocated to accommodate fill-in from row interchanges ($k_l + k_u$ super-diagonals total):

  $$a_{ij} \text{ is stored in } \texttt{ab}(k_l + k_u + 1 + i - j,\, j) \quad \text{for } \max(1, j - k_u) \le i \le \min(n, j + k_l).$$

  On exit, `ab` is overwritten by the upper triangular factor $U$ and the multipliers $m_{ij}$.

- **Triangular Band Matrices:** Use the same format with $k_l = 0$ (upper triangular) or $k_u = 0$ (lower triangular).
- **Symmetric or Hermitian Band Matrices** (with $k$ sub- or super-diagonals):
  - If `uplo = 'U'`: $a_{ij}$ is stored in `ab(k + 1 + i - j, j)` for $\max(1, j - k) \le i \le j$.
  - If `uplo = 'L'`: $a_{ij}$ is stored in `ab(1 + i - j, j)` for $j \le i \le \min(n, j + k)$.

### 5. Rectangular Full Packed (RFP) Storage

RFP stores symmetric, Hermitian, or triangular matrices as compactly as Packed storage ($n(n+1)/2$ elements) while allowing Level 3 BLAS/LAPACK kernels.

For an $n \times n$ triangle (illustrated for even $n$), the triangle is partitioned into two $n/2 \times n/2$ triangles and one $n/2 \times n/2$ square. One triangle is transposed (or conjugate-transposed) and packed next to the other to form an $n \times n/2$ (or $n/2 \times n$) rectangle, enabling standard full-storage routines on the sub-blocks.

There are **eight layout variants**, determined by:
1. $n$ even or odd
2. Normal or transposed/conjugate-transposed packing
3. Lower or upper triangle (`uplo`)

Intel MKL provides direct RFP BLAS routines (e.g., `?hfrk`, `?sfrk`) and conversion routines (`?tpttf` for Packed $\to$ RFP, `?trttf` for Full $\to$ RFP).

---

## Part II: Sparse Matrix Storage Formats

### 1. Compressed Sparse Row (CSR)

CSR compresses non-zero entries row by row into linear arrays. Intel MKL and NIST Sparse BLAS support both **1-based** and **0-based** indexing.

#### 1.1 4-Array CSR (NIST Sparse BLAS / Intel MKL Sparse BLAS)

Specified by four arrays:

- `values` (`nnz`): Real or complex non-zero values in row-major order.
- `columns` (`nnz`): Column index of each corresponding entry in `values`.
- `pointerB` (`m`): Index in `values` of the first non-zero element in row $j$ (at offset `pointerB(j) - pointerB(1) + 1`).
- `pointerE` (`m`): Index such that `pointerE(j) - pointerB(1)` is the last non-zero element in row $j$.

Because `pointerB` and `pointerE` are separate, rows do not need to be stored contiguously, allowing multiple submatrices to share the same `values` and `columns` arrays.

**Example (5×5 non-symmetric matrix $B$ with 13 non-zeros):**

| Indexing | Arrays |
|---|---|
| 1-based | `values   = (1, -1, -3, -2, 5, 4, 6, 4, -4, 2, 7, 8, -5)`<br>`columns  = (1, 2, 4, 1, 2, 3, 4, 5, 1, 3, 4, 2, 5)`<br>`pointerB = (1, 4, 6, 9, 12)`<br>`pointerE = (4, 6, 9, 12, 14)` |
| 0-based | `values   = (1, -1, -3, -2, 5, 4, 6, 4, -4, 2, 7, 8, -5)`<br>`columns  = (0, 1, 3, 0, 1, 2, 3, 4, 0, 2, 3, 1, 4)`<br>`pointerB = (0, 3, 5, 8, 11)`<br>`pointerE = (3, 5, 8, 11, 13)` |

#### 1.2 3-Array CSR (Contiguous Rows)

Replaces `pointerB` and `pointerE` with a single `rowIndex` array of length $m + 1$, where the dummy entry at `rowIndex(m+1)` equals `nnz + 1` (1-based) or `nnz` (0-based). The number of non-zeros in row $i$ is `rowIndex(i+1) - rowIndex(i)`.

For matrix $B$ above:
- **1-based:** `rowIndex = (1, 4, 6, 9, 12, 14)`
- **0-based:** `rowIndex = (0, 3, 5, 8, 11, 13)`

A 3-array matrix can be passed directly to a 4-array routine (`values, columns, pointerB, pointerE`) since `pointerB(i) = rowIndex(i)` and `pointerE(i) = rowIndex(i+1)`:
```fortran
call name_routine(..., values, columns, rowIndex, rowIndex(2), ...)
```

#### 1.3 Direct Sparse Solver Variant (Upper Triangular Symmetric CSR)

Intel MKL direct sparse solvers use the 3-array CSR format with **row-major upper triangular storage** for symmetric/Hermitian matrices (9 non-zeros for the 5×5 symmetric matrix $A$):

- **1-based:** `values = (1, -1, -3, 5, 4, 6, 4, 7, -5)`, `columns = (1, 2, 4, 2, 3, 4, 5, 4, 5)`, `rowIndex = (1, 4, 5, 8, 9, 10)`
- **0-based:** `values = (1, -1, -3, 5, 4, 6, 4, 7, -5)`, `columns = (0, 1, 3, 1, 2, 3, 4, 3, 4)`, `rowIndex = (0, 3, 4, 7, 8, 9)`

**Structurally Symmetric Matrices:** If a non-symmetric matrix has a symmetric sparsity pattern (or is padded with explicit zeros to achieve one, e.g., padding $B$ from 13 to 15 entries), direct solvers can exploit the symmetric structure.

**Direct Solver Restrictions:**
1. Non-zero values within each row must be stored in strictly increasing column order (left to right).
2. No diagonal element may be omitted for symmetric or structurally symmetric matrices—zero diagonal entries must be stored explicitly in `values`.

---

### 2. Compressed Sparse Column (CSC)

The column-major counterpart of CSR (equivalent to CSR of $A^T$). Uses `values` (`nnz`), `rows` (`nnz`), `pointerB` (`n`), and `pointerE` (`n`).

**Example (matrix $B$):**

| Indexing | Arrays |
|---|---|
| 1-based | `values   = (1, -2, -4, -1, 5, 8, 4, 2, -3, 6, 7, 4, -5)`<br>`rows     = (1, 2, 4, 1, 2, 5, 3, 4, 1, 3, 4, 2, 5)`<br>`pointerB = (1, 4, 7, 9, 12)`<br>`pointerE = (4, 7, 9, 12, 14)` |
| 0-based | `values   = (1, -2, -4, -1, 5, 8, 4, 2, -3, 6, 7, 4, -5)`<br>`rows     = (0, 1, 3, 0, 1, 4, 2, 3, 0, 2, 3, 1, 4)`<br>`pointerB = (0, 3, 6, 8, 11)`<br>`pointerE = (3, 6, 8, 11, 13)` |

---

### 3. Coordinate (COO) Format

The simplest and most flexible format: stores three arrays of length `nnz` (`values`, `rows`, `columns`) in any order.

**Example (matrix $C$):**

| Indexing | Arrays |
|---|---|
| 1-based | `values  = (1, -1, -3, -2, 5, 4, 6, 4, -4, 2, 7, 8, -5)`<br>`rows    = (1, 1, 1, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5)`<br>`columns = (1, 2, 3, 1, 2, 3, 4, 5, 1, 3, 4, 2, 5)` |
| 0-based | `values  = (1, -1, -3, -2, 5, 4, 6, 4, -4, 2, 7, 8, -5)`<br>`rows    = (0, 0, 0, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4)`<br>`columns = (0, 1, 2, 0, 1, 2, 3, 4, 0, 2, 3, 1, 4)` |

---

### 4. Block Sparse Row (BSR) Format

Groups non-zeros into dense blocks of fixed size (e.g., $2 \times 2$). Any block with at least one non-zero is stored in full (including zeros inside the block).

- **Block order:** Blocks are ordered row-major across the block matrix.
- **In-block element order:** Column-major for **1-based** indexing; row-major for **0-based** indexing.
- **4-array form (NIST Sparse BLAS):** `values`, `columns` (block column indices), `pointerB`, `pointerE` (length = number of block rows).
- **3-array form:** `values`, `columns`, `rowIndex` (length = number of block rows + 1).
- **Symmetric matrices:** Only the upper or lower triangular blocks are stored.

**Example (matrix $D$ as a $3 \times 3$ matrix of $2 \times 2$ blocks, 5 non-zero blocks):**

- **1-based (4-array):**
  `values   = (1, 2, 0, 1,  6, 8, 7, 2,  1, 5, 4, 1,  4, 0, 3, 0,  7, 0, 2, 0)`
  `columns  = (1, 2, 2, 2, 3)`
  `pointerB = (1, 3, 4)`
  `pointerE = (3, 4, 6)`
- **0-based (4-array):**
  `values   = (1, 0, 2, 1,  6, 7, 8, 2,  1, 4, 5, 1,  4, 3, 0, 0,  7, 2, 0, 0)`
  `columns  = (0, 1, 1, 1, 2)`
  `pointerB = (0, 2, 3)`
  `pointerE = (2, 3, 5)`

*(Note: In the original `Readme Matrix Storage sparse.docx`, the 1-based 3-array example lists element 12 of `values` as `2` instead of `1`.)*

---

### 5. Diagonal & Band-like Sparse Formats

#### Diagonal (DIA)
Used when non-zeros cluster along a few diagonals (common in finite element / finite difference discretizations).
- `values(lval, ndiag)`: 2-D array where each column holds one non-empty diagonal, preserving original row numbers. Diagonals in the lower triangle are padded at the top; diagonals in the upper triangle are padded at the bottom.
- `distance(ndiag)`: Signed offset from the main diagonal (`0` = main diagonal, `< 0` = below, `> 0` = above). Must be sorted in increasing order for MKL triangular solvers.
- For symmetric, Hermitian, or skew-symmetric matrices, only the upper or lower triangle needs to be stored.

#### Compressed Diagonal Storage (CDS)
For a banded matrix with left/right half-bandwidths $p$ and $q$, stores sub-diagonals in `val(1:n, -p:q)` (note: reversed dimensions `(-p:q, n)` correspond to LINPACK band format, which is less vectorizable). Stores zeros inside the band and unused corner entries.

#### Stripe Storage
A generalization of CDS (Melhem) for varying bandwidths. A stripe is a set of positions with at most one entry per row and strictly increasing column indices, reducing padding waste at the cost of indirect gather operations during SpMV.

---

### 6. Vector & Parallel Formats (ITPACK / JDS)

#### ELLPACK / ITPACK (Purdue) Storage
All non-zero entries in each row are shifted left and padded with zeros on the right to the maximum row length, stored alongside a matching `col_ind(:,:)` array. Excessive padding occurs if row lengths vary widely.

#### Jagged Diagonal Storage (JDS)
Reduces ITPACK padding by sorting rows in decreasing order of non-zeros per row, then storing the resulting compressed columns ("jagged diagonals") contiguously:
- `perm(1:n)`: Row permutation array.
- `jdiag(:)`: Values of the jagged diagonals in succession.
- `col_ind(:)`: Corresponding column indices.
- `jd_ptr(:)`: Start pointer of each jagged diagonal.

---

### 7. Skyline Storage (SKS)

Well-suited for Cholesky or LU factorization without pivoting because the skyline (variable-band / profile) structure is preserved during elimination.

- **Intel MKL Triangular Skyline (`values`, `pointers`):**
  - **Lower triangle:** Stores each row from its first non-zero element through the diagonal (including intermediate zeros).
  - **Upper triangle:** Stores each column from its first non-zero element down to the diagonal (including intermediate zeros).
  - `pointers(m+1)`: `pointers(i) - pointers(1) + 1` gives the start of row/column $i$, with `pointers(m+1) = nnz + pointers(1)`.
  - MKL Skyline BLAS routines do not support general (non-triangular) matrices directly.
- **Nonsymmetric Skyline (Saad):** Stores each row of the strict lower triangle and each column of the strict upper triangle contiguously in `val(:)`, with an additional pointer array locating the diagonal elements that separate them.

---

## Part III: Direct Solver Theory

### 1. Triangular Factorizations

To solve $Ax = b$ directly, $A$ is factored into triangular matrices so the system can be solved via **forward** and **backward** substitution:

1. **General $LU$ Factorization ($A = LU$):**
   - Factor $A = LU$, giving $L(Ux) = b$.
   - Forward solve: $Ly = b$.
   - Backward solve: $Ux = y$.
2. **Cholesky Factorization (Symmetric / Hermitian Positive Definite):**
   - $A = LL^T$ (real symmetric) or $A = LL^H$ (complex Hermitian), where $L$ is lower triangular.
   - Only $L$ and half of $A$ need to be stored; $U = L^T$ (or $L^H$) is not computed separately.
3. **$LDL^T$ / $LDL^H$ Factorization (Symmetric / Hermitian Indefinite):**
   - $A = LDL^T$ (or $LDL^H$), where $L$ is unit lower triangular and $D$ is diagonal.
   - Only $L$, $D$, and half of $A$ are stored; the backward solve becomes $L^T x = D^{-1} y$.

### 2. Fill-In and Reordering

- **Fill-In:** When factoring a sparse matrix $A = LU$ or $LL^T$, entries that were zero in $A$ can become non-zero in $L$ or $U$. Severe fill-in degrades storage and compute to dense levels.
- **Symmetric Reordering ($B = P A P^T$):** Permuting rows and columns using a permutation matrix $P$ preserves the number of non-zeros in $A$ while dramatically reducing fill-in in the factors of $B$.
- **Three-Step Solve with Reordering:**
  Given $B = P A P^T = LU$, rewriting $Ax = b$ as $P A (P^T P) x = Pb \implies LU(Px) = Pb$ yields:
  1. Forward solve: $Ly = Pb$
  2. Backward solve: $Uz = y$ (or $L^T z = y$ for Cholesky)
  3. Unpermute: $x = P^T z$
