
function A = matrix(k, n)
%MATRIX     MATRIX(K, N) is the N-by-N instance of the matrix number K
%           in the collection [1] (including some of the matrices provided
%           with MATLAB), with all other parameters set to their default.
%           N.B. Only those matrices which take an arbitrary dimension N
%                are included (thus GALLERY is omitted, for example).
%           MATRIX(K) is a string containing the name of the K'th matrix.
%           MATRIX(0) is the number of matrices, i.e. the upper limit for K.
%           Thus to set A to each N-by-N test matrix in turn use a loop like
%                 for k=1:matrix(0)
%                     A = matrix(k, N);
%                     Aname = matrix(k);   % The name of the matrix
%                 end
%           MATRIX(-1) returns the version number and date of the collection.

%  [1] N.J. Higham, A collection of test matrices in MATLAB, Technical Report
%      TR 89-1025, Department of Computer Science, Cornell University, Ithaca,
%      NY 14853, July 1989; also Numerical Analysis Report No. 172, Department
%      of Mathematics, University of Manchester, Manchester, M13 9PL, England,
%      1989.   To appear in ACM Trans. Math. Soft.

% Matrices omitted are: gallery, hadamard, hanowa, lauchli, wathen, wilk.
% Matrices provided with MATLAB that are included here: invhilb, magic.

% Set up string array a few lines at a time to avoid `input buffer line
% overflow'.

matrices = 'augment ';

matrices = [matrices
'cauchy  '; 'chebspec'; 'chebvand'; 'chow    '; 'circul  '; ...
'clement '; 'compan  '; 'condex  '; 'cycol   '; 'dingdong'; ...
'dorr    '; 'dramadah'; 'fiedler '; 'forsythe'; 'frank   '; ...
'gear    '; 'gfpp    '; 'hilb    '; 'invhilb '; 'invol   ';];

matrices = [matrices
'ipjfact '; 'jordan  '; 'kahan   '; 'kms     '; 'krylov  '; ...
'lehmer  '; 'lotkin  '; 'magic   '; 'minij   '; 'moler   '; ...
'ohess   '; 'orthog  '; 'pascal  '; 'pei     '; 'rando   '; ...
'randsvd '; 'riemann '; 'tridiag '; 'triw    '; 'vand    ';];

if nargin == 1
   if k == 0
      [A, temp] = size(matrices);
   elseif k > 0
      A = matrices(k,:);
   else
      % Version number and date of collection.
%     A = 'Version 1.0, July 4, 1989';
%     A = 'Version 1.1, November 15 1989';
      A = 'Version 1.2, May 30 1990';
   end
else
   A = eval( [matrices(k,:) '(n)'] );
end
