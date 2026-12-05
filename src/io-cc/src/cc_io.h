// header files

/*
CC_DATA_READ reads data about a sparse matrix in CC format.
CC_HEADER_READ reads header information about a sparse matrix in CC format.
CC_PRINT prints a sparse matrix in CC format.
CC_PRINT_SOME prints some of a sparse matrix in CC format.
CC_WRITE writes a sparse matrix in CC format to 3 files.
 */

void cc_data_read ( char *prefix, int ncc, int n, int icc[], int ccc[], double acc[] );
void cc_header_read ( char *prefix, int *ncc, int *n );
void cc_print ( int m, int n, int ncc, int icc[], int ccc[], double acc[], char *title );
void cc_print_some ( int i_min, int i_max, int j_min, int j_max, int ncc, int n, int icc[], int ccc[], double acc[], char *title );
void cc_write ( char *prefix, int ncc, int n, int icc[], int ccc[],  double acc[] );

// CC_MV multiplies a CC matrix by a vector
double *cc_mv ( int m, int n, int ncc, int icc[], int ccc[], double acc[], double x[] );

// count rows in a file
int file_row_count ( char *input_filename );

// mainly to convert between 0-based and 1-based indices
void i4vec_dec ( int n, int a[] );
void i4vec_inc ( int n, int a[] );

// read and write index files
void i4vec_data_read ( char *input_filename, int n, int a[] );
void i4vec_write ( char *output_filename, int n, int table[] );

// read and write double values
void r8vec_data_read ( char *input_filename, int n, double x[] );
void r8vec_write ( char *output_filename, int n, double x[] );

// utility functions
int s_len_trim ( char *s );
void timestamp ( );

