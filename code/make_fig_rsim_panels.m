function make_fig_rsim_panels(cfg)
%MAKE_FIG_RSIM_PANELS  Sensor vector, RSIM prediction and ground truth.
%
%   One PNG per sample, in the manuscript layout:
%     [left strip] input sensor vector (Kx1)
%     [middle]     RSIM prediction with the sensor positions overlaid
%     [right]      ground truth, with the shared colour bar
%   All three share one log10 colour axis.
%
%   The axes are positioned explicitly rather than with tiledlayout outer
%   tiles, so the narrow sensor strip renders identically on every MATLAB
%   release from R2021a onwards.

if nargin < 1, cfg = rsim_config(); end
net   = load_rsim_net(cfg);
files = rsim_files(cfg);

rng(cfg.rngSeed);
k   = min(cfg.numPanels, numel(files));
sel = randperm(numel(files), k);

for i = 1:k
    rng(cfg.rngSeed + sel(i));                  % same draw the evaluation uses
    [v, X, sensK] = read_sample(files{sel(i)}, cfg.sensorNum, cfg.epsilon);
    ypred = double(predict(net, v));

    Xs = log_scale(X, cfg.logThreshold);
    cl = log_clim(Xs);
    c  = metrics_pair(X, ypred);

    fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [80 80 760 940]);

    axStrip = axes(fig, 'Position', [0.045 0.06 0.055 0.88]); %#ok<LAXES>
    imagesc(axStrip, log_scale(reshape(double(v), [cfg.sensorNum 1]), cfg.logThreshold), cl);
    axis(axStrip, 'off');
    title(axStrip, 'Sensors');

    axPred = axes(fig, 'Position', [0.13 0.06 0.37 0.88]); %#ok<LAXES>
    imagesc(axPred, log_scale(ypred, cfg.logThreshold), cl); hold(axPred, 'on');
    scatter(axPred, sensK(:,2), sensK(:,1), 26, 'w', 'filled', ...
        'MarkerEdgeColor', 'k', 'LineWidth', 1);
    hold(axPred, 'off');
    axis(axPred, 'image'); axis(axPred, 'off');
    title(axPred, sprintf('RSIM prediction (corr = %.3f)', c));

    axTrue = axes(fig, 'Position', [0.52 0.06 0.37 0.88]); %#ok<LAXES>
    imagesc(axTrue, Xs, cl);
    axis(axTrue, 'image'); axis(axTrue, 'off');
    title(axTrue, 'Ground truth');

    colorbar(axTrue, 'Position', [0.91 0.06 0.022 0.88]);

    save_fig(fig, cfg, sprintf('fig3_rsim_panel_%d.png', i));
    close(fig);
end
end
