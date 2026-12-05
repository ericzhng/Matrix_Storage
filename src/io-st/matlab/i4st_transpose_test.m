function i4st_transpose_test ( )

%*****************************************************************************80
%
%% I4ST_TRANSPOSE_TEST tests I4ST_TRANSPOSE.
%
%  Discussion:
%
%    The matrix is:
%
%      11  12   0   0  15
%      21  22   0   0   0
%       0   0  33   0  35
%       0   0   0  44   0
%      51   0  53   0  55
%
%    The index vectors are 1 based, and so have to be converted to
%    0-base before being written.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    27 September 2018
%
%  Author:
%
%    John Burkardt
%
  m = 5;
  n = 5;
  nst = 11;
  ast = [ 51; 12; 11; 33; 15; 53; 55; 22; 35; 44; 21 ];
  ist = [ 5; 1; 1; 3; 1; 5; 5; 2; 3; 4; 2 ];
  jst = [ 1; 2; 1; 3; 5; 3; 5; 2; 5; 4; 1 ];

  fprintf ( 1, '\n' );
  fprintf ( 1, 'I4ST_TRANSPOSE_TEST\n' );
  fprintf ( 1, '  I4ST_TRANSPOSE transposes an I4ST file.\n' );

  ist(1:nst) = ist(1:nst) - 1;
  jst(1:nst) = jst(1:nst) - 1;

  i_min = min ( ist );
  i_max = max ( ist );
  j_min = min ( jst );
  j_max = max ( jst );

  i4st_header_print ( i_min, i_max, j_min, j_max, m, n, nst );

  i4st_print ( m, n, nst, ist, jst, ast, '  Sparse Triplet data:' );

  [ mt, nt, nstt, istt, jstt, astt ] = i4st_transpose ( m, n, nst, ist, ...
    jst, ast );

  i4st_print ( mt, nt, nstt, istt, jstt, astt, '  Transpose matrix:' );

  return
end

