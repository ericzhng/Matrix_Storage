function st_to_msm_test ( )

%*****************************************************************************80
%
%% st_to_msm_test tests st_to_msm.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    21 March 2019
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
  fprintf ( 1, 'st_to_msm_test\n' );
  fprintf ( 1, '  MATLAB version\n' );
  fprintf ( 1, '  Test st_to_msm.\n' );

  st_to_msm_test01 ( );
%
%  Terminate.
%
  fprintf ( 1, '\n' );
  fprintf ( 1, 'st_to_msm_test:\n' );
  fprintf ( 1, '  Normal end of execution.\n' );
  fprintf ( 1, '\n' );
  timestamp ( );

  rmpath ( src_dir );

  return
end

