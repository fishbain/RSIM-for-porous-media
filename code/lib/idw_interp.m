function Fint = idw_interp(X0, F0, Xint, p, rad, L)
%IDW_INTERP  Inverse distance weighting on an L-metric.
%   Defaults: p = 2 (weight exponent), rad = inf (no cutoff), L = 2 (Euclidean).

if nargin < 6 || isempty(L),   L   = 2;   end
if nargin < 5 || isempty(rad), rad = inf; end
if nargin < 4 || isempty(p),   p   = 2;   end

Q    = size(Xint, 1);
Fint = zeros(Q, 1);
for i = 1:Q
    dx = abs(X0(:,1) - Xint(i,1)).^L;
    dy = abs(X0(:,2) - Xint(i,2)).^L;
    D  = (dx + dy).^(1/L);
    D(D == 0)   = eps;
    D(D > rad)  = inf;
    W = 1 ./ (D.^p);
    Fint(i) = sum(W .* F0) / sum(W);
end
end
