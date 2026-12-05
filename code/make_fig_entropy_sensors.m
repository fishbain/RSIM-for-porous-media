function make_fig_entropy_sensors(cfg)
%MAKE_FIG_ENTROPY_SENSORS  Entropy map with the sensor positions overlaid.
%
%   Reproduces the entropy-map figure. The per-pixel entropy is computed over
%   every bundled sample; the white markers are the sensors the shipped
%   network actually uses, read from the sample files themselves.
%
%   The greedy selection is also re-run on this entropy map and written to
%   output/sensors_selected.mat, so the placement step is reproducible at any
%   sensor count.

if nargin < 1, cfg = rsim_config(); end
files = rsim_files(cfg);

fprintf('    entropy over %d samples (%d bins) ...\n', numel(files), cfg.entropyBins);
E = entropy_map(files, cfg.entropyBins);

% Sensors the shipped network uses
[~, ~, sensStored] = read_sample(files{1}, cfg.sensorNum, 0);

% Re-run the placement on this entropy map
sensNew = select_sensors_entropy(E, cfg.sensorNum, cfg.minDistH, cfg.minDistV);
nShared = size(intersect(sensStored, sensNew, 'rows'), 1);
fprintf('    re-selected %d sensors, %d identical to the shipped set\n', ...
        size(sensNew,1), nShared);

fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [80 80 520 900]);
imagesc(E); colormap(gca, 'hot'); hold on;
scatter(sensStored(:,2), sensStored(:,1), 70, 'w', 'filled', ...
    'MarkerEdgeColor', 'k', 'LineWidth', 1.2);
colorbar; axis image off; hold off;
save_fig(fig, cfg, 'fig1_entropy_map_sensors.png');
close(fig);

save(fullfile(cfg.outDir, 'entropy_map.mat'), 'E', 'sensStored', 'sensNew');
sensors = uint16(sensNew); %#ok<NASGU>   % same class as the bundled data files
save(fullfile(cfg.outDir, 'sensors_selected.mat'), 'sensors');
fprintf('    saved entropy_map.mat, sensors_selected.mat\n');
end
