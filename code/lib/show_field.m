function show_field(Y, sensK, cl, ttl)
%SHOW_FIELD  One tile of a field, optionally with the sensor overlay.

nexttile;
imagesc(Y, cl); hold on;
if ~isempty(sensK) && ~all(isnan(Y(:)))
    scatter(sensK(:,2), sensK(:,1), 18, 'w', 'filled', ...
        'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
end
if nargin >= 4 && ~isempty(ttl), title(ttl); end
axis image off; hold off;
end
