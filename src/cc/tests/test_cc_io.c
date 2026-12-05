#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "cc_io.h"

static int test01 ( const char *prefix );
static int test02 ( const char *prefix );

int main ( int argc, char *argv[] )
{
  const char *data_dir = ( argc > 1 ) ? argv[1] : "data";
  char data_prefix[512];

  snprintf ( data_prefix, sizeof ( data_prefix ), "%s/simple", data_dir );

  timestamp ( );
  printf ( "\n" );
  printf ( "CC_IO_TEST\n" );
  printf ( "  C version\n" );
  printf ( "  Test the CC_IO library.\n" );

  if ( test01 ( "test_simple_c" ) != 0 )
  {
    return 1;
  }
  if ( test02 ( data_prefix ) != 0 )
  {
    return 1;
  }

  printf ( "\n" );
  printf ( "CC_IO_TEST\n" );
  printf ( "  Normal end of execution.\n" );
  printf ( "\n" );
  timestamp ( );

  return 0;
}

static int test01 ( const char *prefix )
{
  enum { N = 5, NCC = 12 };

  double acc[NCC] = {
    2.0,  3.0,
    3.0, -1.0,  4.0,
    4.0, -3.0,  1.0, 2.0,
    2.0,
    6.0, 1.0 };

  int ccc[N + 1] = {
    1, 3, 6, 10, 11, 13 };

  int icc[NCC] = {
    1, 2,
    1, 3, 5,
    2, 3, 4, 5,
    3,
    2, 5 };

  int m = N;
  int n = N;
  int ncc = NCC;
  int ncc_read = 0;
  int n_read = 0;

  printf ( "\n" );
  printf ( "TEST01\n" );
  printf ( "  Write a sparse matrix in CC format to 3 files.\n" );
  printf ( "\n" );
  printf ( "  Full rows    M = %d\n", m );
  printf ( "  Full columns N = %d\n", n );
  printf ( "  Full storage   = %d\n", m * n );

  i4vec_dec ( n + 1, ccc );
  i4vec_dec ( ncc, icc );

  cc_print ( m, n, ncc, icc, ccc, acc, "  The matrix in 0-based CC format:" );
  cc_write ( prefix, ncc, n, icc, ccc, acc );

  cc_header_read ( prefix, &ncc_read, &n_read );
  if ( ncc_read != ncc || n_read != n )
  {
    fprintf ( stderr, "TEST01 failed: header mismatch (ncc=%d, n=%d)\n", ncc_read, n_read );
    return 1;
  }

  return 0;
}

static int test02 ( const char *prefix )
{
  double *acc;
  int *ccc;
  int *icc;
  int m;
  int n;
  int ncc;

  printf ( "\n" );
  printf ( "TEST02\n" );
  printf ( "  Read a sparse matrix in CC format from 3 files.\n" );

  cc_header_read ( prefix, &ncc, &n );
  if ( ncc != 12 || n != 5 )
  {
    fprintf ( stderr, "TEST02 failed: unexpected header (ncc=%d, n=%d)\n", ncc, n );
    return 1;
  }

  acc = ( double * ) malloc ( ( size_t ) ncc * sizeof ( double ) );
  ccc = ( int * ) malloc ( ( size_t ) ( n + 1 ) * sizeof ( int ) );
  icc = ( int * ) malloc ( ( size_t ) ncc * sizeof ( int ) );

  cc_data_read ( prefix, ncc, n, icc, ccc, acc );

  m = n;
  cc_print ( m, n, ncc, icc, ccc, acc, "  The matrix in 0-based CC format:" );

  free ( acc );
  free ( ccc );
  free ( icc );

  return 0;
}
