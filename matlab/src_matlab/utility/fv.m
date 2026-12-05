
function [f, e] = fv(b, nk, thmax, noplot)
%FV     Field of values (or numerical range).
%       FV(A, NK, THMAX) evaluates and plots the field of values of the NK
%       largest leading principal submatrices of A, using THMAX equally spaced
%       angles in the complex plane.  The defaults are NK = 1 and THMAX = 20.
%       The eigenvalues of A are displayed as `x'.
%       Alternative usage: [F, E] = FV(A, NK, THMAX, 1) suppresses the plot
%       and returns the field of values plot data in F, with A's eigenvalues
%       in E.

%       Theory:
%       Field of values FV(A) = set of all Rayleigh quotients. FV(A) is a
%       convex set containing the eigenvalues of A.  When A is normal FV(A) is
%       the convex hull of the eigenvalues of A (but not vice versa).
%               z = x'Ax/(x'x),  z' = x'A'x/(x'x)
%               => REAL(z) = x'Hx/(x'x),   H = (A+A')/2
%       so      MIN(EIG(H)) <= REAL(z) <= MAX(EIG(H))
%       with equality for x = corresponding eigenvectors of H.  For these x,
%       RQ(A,x) is on the boundary of FV(A).

%       Reference: A.S. Householder, The Theory of Matrices in Numerical
%       Analysis, Blaisdell, New York, 1964, section 3.3.

%       Original version by A. Ruhe.  Modified by N.J. Higham.
%       The plot is `incorrect' for skew-symmetric matrices!

if nargin < 2, nk = 1; end
if nargin < 3, thmax = 20; end

iu = sqrt(-1);
[n, p] = size(b);
f = [];
z = zeros(2*thmax+1,1);

for m = 1:nk

   ns = n+1-m;
   a = b(1:ns, 1:ns);

   for i = 0:thmax
      th = i/thmax*pi;
      ath = exp(iu*th)*a;               % Rotate A through angle th.
      h = 0.5*(ath + ath');             % Hermitian part of rotated A.
      [x, d] = eig(h);
      [lmbh, k] = sort(real(diag(d)));
      z(1+i) = rq(a,x(:,k(1)));         % RQ's of A corr. to eigenvalues of H
      z(1+i+thmax) = rq(a,x(:,k(ns)));  % with smallest/largest real part.
   end

   f = [f; z];

end

if nargin < 4
   axis('square')
   if norm(imag(f),1) == 0
      % In  case of real f (e.g. Hermitian A) choose [-1,1] for y-range.
      axis([ min(f) max(f) -1 1]);
   end
   plot(real(f), imag(f),'w')      % Plot the field of values
   hold on
   e = eig(b);
   plot(real(e), imag(e), 'xg')    % Plot the eigenvalues too.
   axis('normal'), hold off
   if norm(imag(f),1) == 0
      % Return to auto-scaling
      axis([1 2 3 4]); axis;
   end
end
