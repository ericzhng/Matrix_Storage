function dlap_io_test ( )

%*****************************************************************************80
%
%% DLAP_IO_TEST tests DLAP_IO.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    07 January 2019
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
  fprintf ( 1, 'DLAP_IO_TEST:\n' );
  fprintf ( 1, '  MATLAB version\n' );
  fprintf ( 1, '  Test DLAP_IO.\n' );

  dlap_io_test01 ( );
  dlap_io_test02 ( );
  dlap_io_test03 ( );
  dlap_io_test04 ( );
%
%  Terminate.
%
  fprintf ( 1, '\n' );
  fprintf ( 1, 'DLAP_IO_TEST:\n' );
  fprintf ( 1, '  Normal end of execution.\n' );
  fprintf ( 1, '\n' );
  timestamp ( );

  rmpath ( src_dir );

  return
end