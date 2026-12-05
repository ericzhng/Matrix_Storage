
function see(a, k)
%SEE    Pictures of a matrix and its (pseudo-) inverse.
%       SEE(A) displays MESH(A), MESH(PINV(A)), SEMILOGY(SVD(A),'x'),
%       and (if A is square) FV(A) in four subplot windows.
%       SEE(A,1) uses the full screen for each picture, with a PAUSE in
%       between each one.

if nargin < 2, k = 0; end
[m, n] = size(a);
square = (m == n);

clf
b = pinv(a);
s = svd(a);
zs = (s == zeros(size(s)));
if any( zs )
   s( zs ) = [];  % Remove zeros singular values for semilogy plot.
end

if k == 1,
   mesh(a),                       pause
   mesh(b),                       pause
%  plot(a),                       pause
   semilogy(s, 'xg')
   hold on, semilogy(s, '--'), hold off, pause
   if any(zs), title('Zero(s) omitted'), end
   if square, fv(a); end
else
   subplot(221)
   mesh(a)
   mesh(b)
%  plot(a)
   subplot(223)
   semilogy(s, 'xg')
   hold on, semilogy(s, '--'), hold off
   if any(zs), subplot(223), title('Zero(s) omitted'), subplot(224), end
   if square, fv(a); end
%   subplot
end
