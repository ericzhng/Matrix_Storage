function mm_io_test ( )

%*****************************************************************************80
%
%% mm_io_test tests mm_io.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    21 February 2019
%
%  Author:
%
%    John Burkardt
%
  test_dir = fileparts ( mfilename ( 'fullpath' ) );
  src_dir = fullfile ( test_dir, '..', 'src' );
  addpath ( src_dir );

  timestamp ( );
  fprintf ( 1, '\n' );
  fprintf ( 1, 'mm_io_test\n' );
  fprintf ( 1, '  MATLAB version\n' );
  fprintf ( 1, '  Test mm_io.\n' );

  mm_io_test01 ( );
  mm_io_test02 ( );
  mm_io_test03 ( );
  mm_io_test04 ( );
  mm_io_test05 ( );
  mm_io_test06 ( );
  mm_io_test07 ( );
  mm_io_test08 ( );
  mm_io_test09 ( );
  mm_io_test10 ( );
%
%  Terminate.
%
  fprintf ( 1, '\n' );
  fprintf ( 1, 'mm_io_test\n' );
  fprintf ( 1, '  Normal end of execution.\n' );
  fprintf ( 1, '\n' );
  timestamp ( );

  rmpath ( src_dir );

  return
end
