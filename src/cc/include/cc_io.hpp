#ifndef CC_IO_HPP
#define CC_IO_HPP

#include <string>

/*
  CC_DATA_READ reads data about a sparse matrix in CC format.
  CC_HEADER_READ reads header information about a sparse matrix in CC format.
  CC_PRINT prints a sparse matrix in CC format.
  CC_PRINT_SOME prints some of a sparse matrix in CC format.
  CC_WRITE writes a sparse matrix in CC format to 3 files.
*/
void cc_data_read ( const std::string &prefix, int ncc, int n, int icc[], int ccc[], double acc[] );
void cc_header_read ( const std::string &prefix, int &ncc, int &n );
void cc_print ( int m, int n, int ncc, const int icc[], const int ccc[], const double acc[], const std::string &title );
void cc_print_some ( int i_min, int i_max, int j_min, int j_max, int ncc, int n, const int icc[], const int ccc[], const double acc[], const std::string &title );
void cc_write ( const std::string &prefix, int ncc, int n, const int icc[], const int ccc[], const double acc[] );

// Count rows in a file.
int file_row_count ( const std::string &input_filename );

// Convert between 0-based and 1-based indices.
void i4vec_dec ( int n, int a[] );
void i4vec_inc ( int n, int a[] );

// Read and write index files.
void i4vec_data_read ( const std::string &input_filename, int n, int table[] );
void i4vec_write ( const std::string &output_filename, int n, const int table[] );

// Read and write double values.
void r8vec_data_read ( const std::string &input_filename, int n, double table[] );
void r8vec_write ( const std::string &output_filename, int n, const double x[] );

// Utility functions.
int s_len_trim ( const std::string &s );
void timestamp ( );

#endif // CC_IO_HPP
