function i4st_print ( m, n, nst, ist, jst, ast, title )

%*****************************************************************************80
%
%% I4ST_PRINT prints an I4ST file.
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
%  Parameters:
%
%    Input, integer M, the number of rows.
%
%    Input, integer N, the number of columns.
%
%    Input, integer NST, the number of nonzeros.
%
%    Input, integer IST(NST), JST(NST), the row and column indices.
%
%    Input, integer AST(NST), the nonzero values.
%
%    Input, string TITLE, a title.
%
  fprintf ( 1, '\n' );
  fprintf ( 1, '%s\n', title );
  fprintf ( 1, '  %d rows by %d columns\n', m, n );
  fprintf ( 1, '\n' );

  for k = 1 : nst
    fprintf ( 1, '  %8d  %8d  %8d  %8d\n', k, ist(k), jst(k), ast(k) );
  end

  return
end
