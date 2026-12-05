#ifndef CC_IO_H
#define CC_IO_H

#ifdef __cplusplus
extern "C" {
#endif

/*
  CC_DATA_READ reads data about a sparse matrix in CC format.
  CC_HEADER_READ reads header information about a sparse matrix in CC format.
  CC_PRINT prints a sparse matrix in CC format.
  CC_PRINT_SOME prints some of a sparse matrix in CC format.
  CC_WRITE writes a sparse matrix in CC format to 3 files.
*/
void cc_data_read ( const char *prefix, int ncc, int n, int icc[], int ccc[], double acc[] );
void cc_header_read ( const char *prefix, int *ncc, int *n );
void cc_print ( int m, int n, int ncc, const int icc[], const int ccc[], const double acc[], const char *title );
void cc_print_some ( int i_min, int i_max, int j_min, int j_max, int ncc, int n, const int icc[], const int ccc[], const double acc[], const char *title );
void cc_write ( const char *prefix, int ncc, int n, const int icc[], const int ccc[], const double acc[] );

/* CC_MV multiplies a CC matrix by a vector. */
double *cc_mv ( int m, int n, int ncc, const int icc[], const int ccc[], const double acc[], const double x[] );

/* Count rows in a file. */
int file_row_count ( const char *input_filename );

/* Convert between 0-based and 1-based indices. */
void i4vec_dec ( int n, int a[] );
void i4vec_inc ( int n, int a[] );

/* Read and write index files. */
void i4vec_data_read ( const char *input_filename, int n, int a[] );
void i4vec_write ( const char *output_filename, int n, const int table[] );

/* Read and write double values. */
void r8vec_data_read ( const char *input_filename, int n, double x[] );
void r8vec_write ( const char *output_filename, int n, const double x[] );

/* Utility functions. */
int s_len_trim ( const char *s );
void timestamp ( void );

#ifdef __cplusplus
}
#endif

#endif /* CC_IO_H */
