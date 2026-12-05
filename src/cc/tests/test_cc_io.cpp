#include <iostream>
#include <string>
#include <vector>

#include "cc_io.hpp"

using namespace std;

static int test01 ( const string &prefix );
static int test02 ( const string &prefix );

int main ( int argc, char *argv[] )
{
  string data_dir = ( argc > 1 ) ? argv[1] : "data";
  string data_prefix = data_dir + "/simple";

  timestamp ( );
  cout << "\n";
  cout << "CC_IO_PRB\n";
  cout << "  C++ version\n";
  cout << "  Test the CC_IO library.\n";

  if ( test01 ( "test_simple_cpp" ) != 0 )
  {
    return 1;
  }
  if ( test02 ( data_prefix ) != 0 )
  {
    return 1;
  }

  cout << "\n";
  cout << "CC_IO_PRB\n";
  cout << "  Normal end of execution.\n";
  cout << "\n";
  timestamp ( );

  return 0;
}

static int test01 ( const string &prefix )
{
  const int N = 5;
  const int NCC = 12;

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

  cout << "\n";
  cout << "TEST01\n";
  cout << "  Write a sparse matrix in CC format to 3 files.\n";
  cout << "\n";
  cout << "  Full rows    M = " << m << "\n";
  cout << "  Full columns N = " << n << "\n";
  cout << "  Full storage   = " << m * n << "\n";

  i4vec_dec ( n + 1, ccc );
  i4vec_dec ( ncc, icc );

  cc_print ( m, n, ncc, icc, ccc, acc, "  The matrix in 0-based CC format:" );
  cc_write ( prefix, ncc, n, icc, ccc, acc );

  cc_header_read ( prefix, ncc_read, n_read );
  if ( ncc_read != ncc || n_read != n )
  {
    cerr << "TEST01 failed: header mismatch (ncc=" << ncc_read << ", n=" << n_read << ")\n";
    return 1;
  }

  return 0;
}

static int test02 ( const string &prefix )
{
  int m;
  int n;
  int ncc;

  cout << "\n";
  cout << "TEST02\n";
  cout << "  Read a sparse matrix in CC format from 3 files.\n";

  cc_header_read ( prefix, ncc, n );
  if ( ncc != 12 || n != 5 )
  {
    cerr << "TEST02 failed: unexpected header (ncc=" << ncc << ", n=" << n << ")\n";
    return 1;
  }

  vector<double> acc ( ncc );
  vector<int> ccc ( n + 1 );
  vector<int> icc ( ncc );

  cc_data_read ( prefix, ncc, n, icc.data ( ), ccc.data ( ), acc.data ( ) );

  m = n;
  cc_print ( m, n, ncc, icc.data ( ), ccc.data ( ), acc.data ( ), "  The matrix in 0-based CC format:" );

  return 0;
}
