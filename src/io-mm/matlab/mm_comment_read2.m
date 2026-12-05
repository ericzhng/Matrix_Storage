function comment = mm_comment_read2 ( input_unit )

%*****************************************************************************80
%
%% MM_COMMENT_READ reads a comment from a Matrix Market file.
%
%  Discussion:
% 
%     This routine simply reads one line from the file.  Comment
%     lines begin with a '%' character, and must occur between the
%     header line and the size line.  It is up to the user to
%     examine the line returned by this routine, and, if it does not
%     begin with a comment character, then the user may do any of:
%     *) terminate the processing, because you simply wanted to see comments;
%     *) backspace the file, so the line can be processed by MM_SIZE_READ_FILE;
%     *) simply pass the line returned by this routine directly
%        to MM_SIZE_READ_STRING.
% 	   
%  Licensing:
%
%    This code is distributed under the GNU LGPL license.
%
%  Modified:
%
%    30 April 2004
%
%  Author:
%
%    John Burkardt
%
%  Parameters:
%
%   Input, integer INPUT_UNIT, the input unit identifier.
%
%   Output, character * ( * ) COMMENT, the next line of the file.
%

% Read through comments, ignoring them
comment = [];

while 1
	pos = ftell(input_unit)
    commentline = fgets(input_unit);
    if ~isempty(commentline) && commentline(1) == '%'
        comment = strcat(comment, commentline, '\n');
    else
        break;
    end
end

fseek(input_unit, pos, 'bof');

end

% Done.
