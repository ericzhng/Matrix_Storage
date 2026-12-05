
function C = augment(A)
%AUGMENT  AUGMENT(A) is the square matrix [EYE(m) A; A' ZEROS(n)] of dimension
%         m+n, where A is m-by-n.  It is the symmetric and indefinite
%         coefficient matrix of the augmented system associated with a least
%         squares problem minimize NORM(A*x-b).
%         Special case: if A is a scalar, n say, then AUGMENT(A) is the same
%                       as AUGMENT(RAND(p,q)) where n = p+q and p = ROUND(n/2),
%                       that is, a random augmented matrix of dimension n is
%                       produced.

%   Reference:  G.H. Golub and C.F. Van Loan, Matrix Computations, Second
%   Edition, Johns Hopkins University Press, Baltimore, Maryland, 1989, p. 253.

[m, n] = size(A);

if max(m,n) == 1
   n = A;
   p = round(n/2);
   q = n - p;
   A = rand(p,q);
   m = p; n = q;
end

C = [eye(m) A; A' zeros(n)];
