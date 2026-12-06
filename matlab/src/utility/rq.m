
function z = rq(a,x)
%RQ      RQ(A,x) is the Rayleigh quotient of A and x, x'*A*x/(x'*x).

%        This routine is called by FV.

z = x'*a*x/(x'*x);
