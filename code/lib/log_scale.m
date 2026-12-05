function y = log_scale(x, t)
%LOG_SCALE  Display transform used throughout the manuscript figures.
%
%   Values below the threshold t are set to zero, then log10 is applied.
%   Zeros therefore map to -Inf, which imagesc clamps to the bottom of the
%   colour axis. Metrics are never computed on this transform.

if nargin < 2 || isempty(t), t = 20; end
x = double(x);
y = log10(x .* (x >= t));
end
