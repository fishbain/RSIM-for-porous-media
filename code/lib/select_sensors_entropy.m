function sel = select_sensors_entropy(E, numPixels, minDistH, minDistV)
%SELECT_SENSORS_ENTROPY  Greedy highest-entropy sensor placement.
%
%   Walks the entropy ranking from the top and keeps a pixel only if it is at
%   least minDistV rows and minDistH columns away from every pixel already
%   chosen. Returns an up-to-numPixels x 2 array of [row col].

[~, li]  = sort(E(:), 'descend');
[r, c]   = ind2sub(size(E), li);
sel      = zeros(0, 2);

for i = 1:numel(li)
    if size(sel, 1) >= numPixels, break; end
    cand = [r(i) c(i)];
    if isempty(sel) || all(~(abs(sel(:,1) - cand(1)) < minDistV & ...
                             abs(sel(:,2) - cand(2)) < minDistH))
        sel(end+1, :) = cand; %#ok<AGROW>
    end
end

if size(sel,1) < numPixels
    warning('select_sensors_entropy:underfilled', ...
        'Only %d of %d sensors fit the minimum spacing.', size(sel,1), numPixels);
end
end
