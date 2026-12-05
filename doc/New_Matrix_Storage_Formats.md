# New Matrix Storage Formats

Formats introduced from 2020 onwards, as of December 2026. This is a selection found by web search, not a complete survey. Established formats are in [Classical_Matrix_Storage_Formats.md](Classical_Matrix_Storage_Formats.md).

**Reading the figures:** performance numbers are the authors' own, measured on different hardware, matrices and baselines. They cannot be compared across formats.

**Evidence level**

| Level | Meaning |
|---|---|
| A | Paper text read |
| B | Abstract or search summary only |
| C | General knowledge, not checked against a source |

## 1. General-purpose SpMV formats

### HCSR (Hierarchical CSR), 2026, evidence A
Splits the matrix into fixed-size blocks and stores each non-empty block as CSR or COO, depending on how full it is. Values and column indices are shared arrays, with extra block offset and type arrays. It targets RISC-V vector processors.
Source: [arXiv:2609.11352](https://arxiv.org/html/2609.11352v2)

### PackSELL, 2026, evidence A
Builds on SELL-C-sigma. Column indices are stored as differences from the previous nonzero, and each difference is packed with its value into one 32-bit word. The split between index bits and value bits is adjustable. It targets GPUs.
Source: [arXiv:2604.13433](https://arxiv.org/html/2604.13433)

### SRB-ELL, 2025, evidence B
Groups rows into blocks, sorts them by length and removes empty rows to reduce ELL padding. It targets vector architectures with on-chip scratchpad memory.
Source: [Applied Sciences 15(17)](https://www.mdpi.com/2076-3417/15/17/9811)

### CoD-SELL, 2026, evidence B
A SELL-based GPU format that compresses nonzero location information using a dictionary. No primary source was located, so details are unconfirmed.

### Comparison

| Format | Pros | Cons |
|---|---|---|
| HCSR | Better locality for the input vector; reported 13% to 36% average gain over the best CSR on 8 cores | Block size must be tuned; COO blocks run scalar code; tested on RISC-V only |
| PackSELL | Smaller memory footprint; flexible reduced precision; up to 1.63x over the cuSPARSE SELL kernel | Fewer value bits lose accuracy; weak on scattered or small matrices; keeps SELL padding problem; one GPU tested |
| SRB-ELL | Less padding than ELL | Aimed at specific hardware; not verified in detail |
| CoD-SELL | Intended to reduce index storage | Not enough information to assess |

## 2. Formats for sparse neural network and LLM weights

### 2:4 Semi-Structured Sparsity, 2021, evidence C
In every group of four values, two are zero. Only the two remaining values and a 2-bit position for each are stored, and NVIDIA tensor cores (Ampere and later) process them directly.

### EC-CSR, 2025, evidence A
Extracts blocks of rows that share columns, then stores column indices as 4-bit or 8-bit differences from a base index. Values are rearranged for efficient GPU memory access.
Source: [arXiv:2507.12205](https://arxiv.org/html/2507.12205v1)

### MACKO, 2025, evidence B
A GPU format and kernel for pruned LLM weights with 30% to 90% unstructured sparsity, needing no tensor cores.
Source: [arXiv:2511.13061](https://arxiv.org/abs/2511.13061), [code](https://github.com/vlejd/macko_spmv)

### TwELL (Tile-wise ELLPACK), 2026, evidence A
Splits columns into tiles and applies ELL packing inside each tile, with values, indices and per-tile counts. The format can be produced at the end of a tiled matrix multiplication, avoiding a separate conversion step.
Source: [arXiv:2603.23198](https://arxiv.org/html/2603.23198v2)

### Three-Layer Format (unnamed), 2026, evidence A
Layer 1 holds a 2:4 structured part for tensor cores. Layer 2 places surplus nonzeros into unused slots, located by 4-bit distances. Layer 3 keeps the small remainder in CSR.
Source: [arXiv:2607.08786](https://arxiv.org/html/2607.08786v1)

### Comparison

| Format | Sparsity type | Pros | Cons |
|---|---|---|---|
| 2:4 | Fixed pattern | Hardware acceleration; very small index cost | Forces exactly 50% pattern; pruning can reduce model accuracy |
| EC-CSR | Moderate (70% to 90% tested) | 34% to 39% smaller than CSR at FP32 with 8-bit differences | Preprocessing cost; 4-bit version pads heavily at 90% sparsity |
| MACKO | Unstructured (30% to 90%) | No tensor cores or precomputation; 1.5x memory saving at 50% sparsity | Only the abstract was read, so limitations are unknown |
| TwELL | Activations with few nonzeros per tile | Cheap to build on the fly; fused kernels | Needs a small known maximum per tile; possible overflow; NVIDIA Hopper focus |
| Three-layer | Unstructured, about 50% to 70% | Beats dense multiplication at 50% sparsity; lower peak memory | Needs tensor cores and high-bandwidth memory; no gain over a rival at high sparsity; conversion cost |

## 3. Sparse input vector format

### Dual-View Blocked Storage (DB-SpMSpV), 2026, evidence A
Uses 16 x 16 blocks with both block-level CSR and CSC indexes over one shared copy of the data. Each block is stored as COO, dense or a compressed form according to its contents. The paper names the framework, not the format.
Source: [arXiv:2608.16308](https://arxiv.org/html/2608.16308)

| Pros | Cons |
|---|---|
| Supports row-driven and column-driven traversal without duplicating data; about 61% less memory than keeping CSR and CSC | Built for sparse input vectors; plain SpMV may be better for dense ones; runtime selection overhead; two GPUs tested |

## 4. Interchange format

### Binsparse, 2025, evidence A
A specification for storing sparse matrices and tensors in binary. A JSON descriptor records the format, shape and data types, and the arrays are held in HDF5, Zarr or NPZ containers. It is a container standard, not a new compute layout.

Predefined layouts: DVEC, CVEC, DMATR, DMATC, CSR, CSC, DCSR, DCSC, COOR and COOC. Custom layouts can be described level by level.

Source: [arXiv:2506.19175](https://arxiv.org/html/2506.19175), [specification](https://github.com/Binsparse/binsparse-specification)

| Pros | Cons |
|---|---|
| Much faster reads than Matrix Market (26.5x average for warm-cache CSR); smaller files; portable across languages | Not human readable; compression slows reads and writes; distributed writing is still future work; adoption still growing |

## 5. Overall comparison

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

## 6. Which to consider

| Need | Candidate |
|---|---|
| Fast, portable matrix files | Binsparse |
| Reduced-precision GPU solvers | PackSELL |
| SpMV on RISC-V | HCSR |
| Pruned LLM weights on GPU | 2:4, MACKO, EC-CSR or the three-layer format, depending on sparsity |
| Sparse vectors or graph traversal | DB-SpMSpV blocks |

Most of these are research proposals, many of them preprints. Benchmark against CSR or SELL-C-sigma before adopting one.
