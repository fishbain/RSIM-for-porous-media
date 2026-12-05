function E = entropy_map(files, numBins)
%ENTROPY_MAP  Per-pixel Shannon entropy across a set of fields.
%
%   E = ENTROPY_MAP(files, numBins) stacks every field in files and returns
%   the entropy, in bits, of each pixel's value distribution over the stack.

if nargin < 2 || isempty(numBins), numBins = 64; end

n  = numel(files);
S1 = load(files{1});
X1 = local_field(S1, files{1});
[m, k] = size(X1);

stack = zeros(m, k, n, 'single');
stack(:,:,1) = single(X1);
kept = 1;

for i = 2:n
    Si = load(files{i});
    Xi = local_field(Si, files{i});
    if ~isequal(size(Xi), [m k])
        warning('entropy_map:sizeMismatch', 'Skipping %s (%dx%d)', ...
            files{i}, size(Xi,1), size(Xi,2));
        continue;
    end
    kept = kept + 1;
    stack(:,:,kept) = single(Xi);
end
stack = stack(:,:,1:kept);

E = zeros(m, k);
for r = 1:m
    for c = 1:k
        E(r,c) = local_entropy(squeeze(stack(r,c,:)), numBins);
    end
end
end

function X = local_field(S, fpath)
if isfield(S, 'X')
    X = double(S.X); return;
end
fn = setdiff(fieldnames(S), {'sensors', 'selectedPixels'});
for k = 1:numel(fn)
    cand = S.(fn{k});
    if isnumeric(cand) && ismatrix(cand) && ~isvector(cand) && min(size(cand)) > 2
        X = double(cand); return;
    end
end
error('entropy_map:noField', 'No 2D field found in %s', fpath);
end

function H = local_entropy(v, numBins)
v = double(v(:));
v = v(isfinite(v));
if isempty(v), H = 0; return; end
vmax = max(v); vmin = min(v);
if vmax - vmin < eps(max(1, abs(vmax))), H = 0; return; end
counts = histcounts(v, linspace(vmin, vmax, numBins+1));
if ~any(counts), H = 0; return; end
p = counts / sum(counts);
p = p(p > 0);
H = -sum(p .* log2(p));
end
