function cc_io_test ( )

%*****************************************************************************80
%
%% CC_IO_TEST tests the CC_IO library.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    10 December 2018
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
  fprintf ( 1, 'CC_IO_TEST\n' );
  fprintf ( 1, '  MATLAB version\n' );
  fprintf ( 1, '  Test the CC_IO library.\n' );

  cc_io_test01 ( );
  cc_io_test02 ( );
%
%  Terminate.
%
  fprintf ( 1, '\n' );
  fprintf ( 1, 'CC_IO_TEST\n' );
  fprintf ( 1, '  Normal end of execution.\n' );
  fprintf ( 1, '\n' );
  timestamp ( );

  rmpath ( src_dir );

  return
end
