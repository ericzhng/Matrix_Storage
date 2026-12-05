
function J = jordan(n, lambda)
%JORDAN  JORDAN(N, LAMBDA) is the N-by-N Jordan block with eigenvalue LAMBDA.
%        LAMBDA = 1 is the default.

if nargin == 1, lambda = 1; end

J = lambda*eye(n) + diag(ones(n-1,1),1);
function A = ipjfact(n, k)
%IPJFACT   A = IPJFACT(N, K) is the matrix with
%                    A(i,j) = (i+j)!    (K=0, default)
%                    A(i,j) = 1/(i+j)!  (K=1)
%          Both are  Hankel matrices.

%          Suggested by P.R. Graves-Morris.

if nargin == 1, k = 0; end

c = cumprod(2:n+1);
d = cumprod(n+1:2*n) * c(n-1);

A = hankel(c, d);

if k == 1
   A = ones(A)./A;
end
