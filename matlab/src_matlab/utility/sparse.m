
function sparse(A, tol, x, y)
% SPARSE  SPARSE(A) plots the sparsity pattern of a matrix A, showing
%         an `x' for every nonzero element.
%         SPARSE(A, TOL) plots the elements bigger than TOL in absolute value.
%         SPARSE(A,TOL,x,y) overlays the current graphics screen taking (x,y)
%         as the origin.

if nargin <= 2
   x = 1; y = 1;
end
if nargin == 1, tol = 0; end

[m, n] = size(A);
A = A(m:-1:1,:)';

[m, n] = size(A);
if nargin <= 2
   clg
   hold off
   axis([1, m, 1, n])
else
   hold on
end

for j=n:-1:1
    plot( (j+y-1) .* [zeros(x-1,1); (abs(A(:,j))>tol)], 'wx' );
    hold on
end
hold off
