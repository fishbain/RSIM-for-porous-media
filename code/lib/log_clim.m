function cl = log_clim(Xs)
%LOG_CLIM  Safe colour limits for a log-scaled field (zeros map to -Inf).
hi = max(Xs(isfinite(Xs)));
if isempty(hi) || hi <= 0
    cl = [0 1];
else
    cl = [0, hi + 1e-12];
end
end
