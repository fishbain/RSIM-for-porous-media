function make_fig_sensor_sweep(cfg)
%MAKE_FIG_SENSOR_SWEEP  Reconstruction accuracy against the number of sensors.
%
%   Plots the recorded sweep in data/sensor_sweep.csv: mean correlation and
%   mean RMSE on the held-out test split for networks trained at each sensor
%   count. The dashed line at K = 50 marks where the minimum sensor spacing
%   was relaxed from 20 to 10 pixels, which is why the curve steps back there.
%
%   The sweep itself is not recomputed here: each point needs its own trained
%   network. Use train_rsim to regenerate any single point.

if nargin < 1, cfg = rsim_config(); end
T = readtable(cfg.sweepFile);

fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [80 80 1100 430]);
tiledlayout(fig, 1, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

nexttile;
plot(T.NumSensors, T.MCorr, 'o-', 'LineWidth', 1.6, 'MarkerSize', 5);
xline(50, '--', 'spacing 20 \rightarrow 10', 'LabelVerticalAlignment', 'bottom');
grid on; xlabel('Number of sensors'); ylabel('Mean correlation');
ylim([0 1]); title('MCorr');

nexttile;
plot(T.NumSensors, T.MRMSE, 'o-', 'LineWidth', 1.6, 'MarkerSize', 5);
xline(50, '--', 'spacing 20 \rightarrow 10', 'LabelVerticalAlignment', 'bottom');
grid on; xlabel('Number of sensors'); ylabel('Mean RMSE');
title('MRMSE');

save_fig(fig, cfg, 'fig5_sensor_sweep.png');
close(fig);

% Sub-figure limited to the 1-50 regime, as used in the manuscript
m = T.NumSensors <= 50;
fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [80 80 1100 430]);
tiledlayout(fig, 1, 2, 'Padding', 'compact', 'TileSpacing', 'compact');
nexttile;
plot(T.NumSensors(m), T.MCorr(m), 'o-', 'LineWidth', 1.6, 'MarkerSize', 5);
grid on; xlabel('Number of sensors'); ylabel('Mean correlation'); ylim([0 1]); title('MCorr');
nexttile;
plot(T.NumSensors(m), T.MRMSE(m), 'o-', 'LineWidth', 1.6, 'MarkerSize', 5);
grid on; xlabel('Number of sensors'); ylabel('Mean RMSE'); title('MRMSE');
save_fig(fig, cfg, 'fig5_sensor_sweep_1to50.png');
close(fig);
end
