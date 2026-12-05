function n = s_len_trim ( s )

%*****************************************************************************80
%
%% S_LEN_TRIM returns the length of a string to the last nonblank.
%
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    14 February 2003
%
%  Author:
%
%    John Burkardt
%
%  Parameters:
% 
%     Input, string S, a string.
% 
%     Output, int S_LEN_TRIM, the length of the string to the last nonblank.
%     If S_LEN_TRIM is 0, then the string is entirely blank.
%
    s1 = deblank(s);
    n = strlength(s1);
end
