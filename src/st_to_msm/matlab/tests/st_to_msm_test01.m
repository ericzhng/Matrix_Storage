function st_to_msm_test01 ( )

%*****************************************************************************80
%
%% ST_TO_MSM_TEST01 tests ST_TO_MSM.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    02 November 2008
%
%  Author:
%
%    John Burkardt
%
  fprintf ( 1, '\n' );
  fprintf ( 1, 'ST_TO_MSM_TEST01\n' );
  fprintf ( 1, '  Use ST_TO_MSM to read an ST file,\n' );
  fprintf ( 1, '  and create a MATLAB Sparse Matrix.\n' );

  test_dir = fileparts ( mfilename ( 'fullpath' ) );
  data_dir = fullfile ( test_dir, '..', '..', 'data' );
  input_file = fullfile ( data_dir, 'st_to_msm_test01.st' );

  b = st_to_msm ( input_file );

  b

  return
end
