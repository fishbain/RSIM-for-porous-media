function make_fig_field_montage(cfg)
%MAKE_FIG_FIELD_MONTAGE  2x4 montage of example concentration fields.
%
%   Reproduces the montage of ground-truth fields. Every tile is drawn on one
%   shared log10 colour axis computed over all the fields shown, so the tiles
%   are directly comparable and the single colour bar is meaningful.
%
%   Built with tiledlayout rather than montage(), so the Image Processing
%   Toolbox is not required.

if nargin < 1, cfg = rsim_config(); end
files = rsim_files(cfg);

rng(cfg.rngSeed);
k   = min(cfg.montageCount, numel(files));
sel = randperm(numel(files), k);

% Load first, so every tile can share one colour axis
F = cell(1, k);
for i = 1:k
    [~, X] = read_sample(files{sel(i)}, cfg.sensorNum, 0);
    F{i} = log_scale(X, cfg.logThreshold);
end
allVals = cell2mat(cellfun(@(A) A(:), F, 'UniformOutput', false));
cl = log_clim(allVals(:));

fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [60 60 1400 760]);
tiledlayout(fig, 2, ceil(k/2), 'TileSpacing', 'compact', 'Padding', 'compact');

for i = 1:k
    nexttile;
    imagesc(F{i}, cl);
    axis image off;
end

cb = colorbar; cb.Layout.Tile = 'east';
save_fig(fig, cfg, 'fig2_field_montage.png');
close(fig);
end
