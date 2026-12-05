function st_to_mm_test ( )

%*****************************************************************************80
%
%% st_to_mm_test tests st_to_mm.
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
  addpath ( './src' );

  timestamp ( );
  fprintf ( 1, '\n' );
  fprintf ( 1, 'st_to_mm_test\n' );
  fprintf ( 1, '  MATLAB version\n' );
  fprintf ( 1, '  Test st_to_mm.\n' );

  st_to_mm_test01 ( );
%
%  Terminate.
%
  fprintf ( 1, '\n' );
  fprintf ( 1, 'st_to_mm_test:\n' );
  fprintf ( 1, '  Normal end of execution.\n' );
  fprintf ( 1, '\n' );
  timestamp ( );

  rmpath ( './src' );

  return
end
