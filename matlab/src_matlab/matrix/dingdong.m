
function A = dingdong(n)
%DINGDONG  A = DINGDONG(N) is the symmetric N-by-N Hankel matrix with
%                         A(i,j) = 0.5/(N-i-j+1.5).
%          The eigenvalues of A cluster around PI/2 and -PI/2.

%   Invented by F.N. Ris.

%   Reference:  J.C. Nash, Compact Numerical Methods for Computers: Linear
%   Algebra and Function Minimisation, Adam Hilger, Bristol, and John Wiley,
%   New York, 1979, p. 210.

p= -2*(1:n) + (n+1.5);
A = cauchy(p);
