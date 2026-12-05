
function H = hadamard(n)
%HADAMARD  HADAMARD(N) is a Hadamard matrix of order N, that is, a matrix H
%          with elements 1 or -1 such that H*H' = N*EYE(N).
%          An N-by-N Hadamard matrix with N>2 exists only REM(N,4)=0.
%          This function handles only the cases where N, N/12 or N/20
%          is a power of 2.

%          This is an expanded version of a routine supplied with MATLAB.

%          Reference: S.W. Golomb and L.D. Baumert, The search for Hadamard
%          matrices, Amer. Math. Monthly, 70 (1963) pp. 12-17.

if n ~= 2 & rem(n,4) ~= 0
 error('For an NxN Hadamard matrix to exist, N must be 2 or a multiple of 4.')
end

k2 = log(n)/log(2);
k12 = log(n/12)/log(2);
k20 = log(n/20)/log(2);

if k2 == fix(k2)
   H = [1  1
        1 -1];
   k = k2-1;

elseif k12 == fix(k12)
   H = toeplitz( [-1 -1 1 -1 -1 -1 1 1 1 -1 1 ], ...
                 [-1 1 -1 1 1 1 -1 -1 -1 1 -1] );
   H = [ones(1,12); ones(11,1)  H];
   k = k12;

elseif k20 == fix(k20)
   H = hankel( [ -1 -1 1 1 -1 -1 -1 -1 1 -1 1 -1 1 1 1 1 -1 -1 1], ...
               [1 -1 -1 1 1 -1 -1 -1 -1 1 -1 1 -1 1 1 1 1 -1 -1] );
   H = [ones(1,20); ones(19,1)  H];
   k = k20;

else
   error('Sorry, can''t handle that value of N.')
end

%  Kronecker product construction.
for i=1:k
    H = [H  H
         H -H];
end
