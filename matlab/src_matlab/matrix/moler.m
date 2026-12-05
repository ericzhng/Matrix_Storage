
function A = moler(n, alpha)
%MOLER   A = MOLER(N, ALPHA) is the symmetric positive definite N-by-N matrix
%        U'*U where U = TRIW(N, ALPHA).
%        For ALPHA = -1 (the default) A(i,j) = min(i,j)-2, A(i,i) = i.
%        A has one small eigenvalue.

%   Nash (1979) attributes the ALPHA = -1 matrix to Moler.

%   Reference:  J.C. Nash, Compact Numerical Methods for Computers: Linear
%   Algebra and Function Minimisation, Adam Hilger, Bristol, and John Wiley,
%   New York, 1979.   pp. 76, 210.

if nargin == 1, alpha = -1; end

A = triw(n, alpha)'*triw(n, alpha);
