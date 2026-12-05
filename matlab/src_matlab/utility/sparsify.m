
function A = sparsify(A, p)
%SPARSIFY   S = SPARSIFY(A, P) is A with elements randomly set to zero
%           (S = S' if A is square and A = A', i.e. symmetry is preserved).
%           Each element has probability P of being zeroed.
%           Thus on average 100*P percent of the elements of A will be zeroed.
%           Default: P = 0.25.

if nargin < 2, p = 0.25; end
if p<0 | p>1, error('Second parameter must be between 0 and 1 inclusive.'), end

% Is A square and symmetric?
symm = 0;
if min(size(A)) == max(size(A))
   if norm(A-A',1) == 0, symm = 1; end
end

rand('uniform')
if ~symm
   A = A .* (rand(A) > p);        % Unsymmetric case
else
   A = triu(A) .* (rand(A) > p);  % Preserve symmetry
   A = (A + A')/2;
end
