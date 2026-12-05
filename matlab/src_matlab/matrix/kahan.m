
function U = kahan(n, theta)
%KAHAN  KAHAN(N, THETA) is an upper trapezoidal matrix
%       involving a parameter THETA, which has some interesting
%       properties regarding estimation of condition and rank.
%       The matrix is N-by-N unless N is a 2-vector, in which case it
%       is N(1)-by-N(2).  THETA defaults to 0.25.

%       The inverse of KAHAN(N, THETA) is known explicitly: see
%       Higham (1987, p. 588), for example.

%       References:
%       W. Kahan, Numerical linear algebra, Canadian Math. Bulletin,
%       9 (1966), pp. 757-801.
%       N.J. Higham, A survey of condition number estimation for
%       triangular matrices, SIAM Review, 29 (1987), pp. 575-596.

if nargin < 2, theta = 0.25; end

r = n(1);              % Parameter n specifies dimension: r-by-n.
n = n(max(size(n)));

s = sin(theta);
c = cos(theta);

U = eye(n) - c*triu(ones(n), 1);
U = diag(s.^[1:n])*U;
if r > n
C  U(r,n) = 0;         % Extend to an r-by-n matrix.
else
   U = U(1:r,:);       % Reduce to an r-by-n matrix.
end
