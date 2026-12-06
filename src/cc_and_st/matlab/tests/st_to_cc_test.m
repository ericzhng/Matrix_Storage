function st_to_cc_test ( )

%*****************************************************************************80
%
%% st_to_cc_test tests st_to_cc.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    22 March 2019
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
  fprintf ( 1, 'st_to_cc_test\n' );
  fprintf ( 1, '  MATLAB version\n' );
  fprintf ( 1, '  Test st_to_cc.\n' );

  st_to_cc_test01 ( );
  st_to_cc_test02 ( );
  st_to_cc_test03 ( );
  st_to_cc_test04 ( );
%
%  Terminate.
%
  fprintf ( 1, '\n' );
  fprintf ( 1, 'st_to_cc_test\n' );
  fprintf ( 1, '  Normal end of execution.\n' );
  fprintf ( 1, '\n' );
  timestamp ( );

  rmpath ( src_dir );

  return
end