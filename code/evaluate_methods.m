function T = evaluate_methods(cfg)
%EVALUATE_METHODS  Evaluation: RSIM against the classical baselines.
%
%   T = EVALUATE_METHODS(cfg) reconstructs every bundled sample with seven
%   methods and writes the results to the output folder:
%
%     output/summary_metrics.csv   mean RMSE and mean correlation per method
%     output/per_file_metrics.csv  one row per sample
%     output/fig6_comparison_<i>.png   comparison panels (2x4, log10 scale)
%
%   Methods: Linear, Natural and Nearest (scatteredInterpolant), IDW (p = 2),
%   Universal and Ordinary Kriging (PyKrige, optional), and RSIM.
%
%   Metrics follow the manuscript: correlation is the Frobenius cosine
%   similarity after mean-centring both fields, and RMSE is computed on the
%   mean-centred fields. A method that fails on a sample contributes NaN and
%   is excluded from that method's mean.
%
%   Nothing here is interactive. The bundled samples are exactly the held-out
%   test split of the shipped network, so the numbers are directly comparable
%   to the ones reported in the manuscript.

if nargin < 1, cfg = rsim_config(); end

net   = load_rsim_net(cfg);
files = rsim_files(cfg);
N     = numel(files);

methodNames = {'Linear', 'Natural', 'Nearest', 'IDW', 'UK', 'OK', 'RSIM'};
M = numel(methodNames);

RMSE = nan(N, M);
CORR = nan(N, M);
names = strings(N, 1);

% Which samples get a saved panel
rng(cfg.rngSeed);
panelIdx = sort(randperm(N, min(cfg.numComparePanels, N)));

krigeWarned = false;
tic;
for i = 1:N
    rng(cfg.rngSeed + i);                       % reproducible noise draw
    [v, Xtrue, sensK] = read_sample(files{i}, cfg.sensorNum, cfg.epsilon);
    [H, W] = size(Xtrue);
    [~, nm, ex] = fileparts(files{i});
    names(i) = string([nm ex]);

    Ys = sensK(:,1);                            % rows
    Xs = sensK(:,2);                            % cols
    sensorVec = double(v(:));
    [Xq, Yq] = meshgrid(1:W, 1:H);

    Y = cell(1, M);

    F = scatteredInterpolant(Xs, Ys, sensorVec, 'linear', 'linear');
    Y{1} = F(Xq, Yq);
    F = scatteredInterpolant(Xs, Ys, sensorVec, 'natural', 'linear');
    Y{2} = F(Xq, Yq);
    F = scatteredInterpolant(Xs, Ys, sensorVec, 'nearest', 'nearest');
    Y{3} = F(Xq, Yq);

    Y{4} = reshape(idw_interp([Xs Ys], sensorVec, [Xq(:), Yq(:)]), H, W);

    Y{5} = nan(H, W);
    Y{6} = nan(H, W);
    if cfg.usePyKrige
        try
            Y{5} = kriging_pykrige('universal', Xs, Ys, sensorVec, 1:W, 1:H);
            Y{6} = kriging_pykrige('ordinary',  Xs, Ys, sensorVec, 1:W, 1:H);
        catch ME
            if ~krigeWarned
                warning('evaluate_methods:pykrige', ...
                    ['PyKrige is unavailable, the UK and OK baselines will be NaN. ' ...
                     'Reason: %s'], ME.message);
                krigeWarned = true;
            end
        end
    end

    Y{7} = double(predict(net, v));

    for m = 1:M
        [CORR(i,m), RMSE(i,m)] = metrics_pair(Xtrue, Y{m});
    end

    if any(panelIdx == i)
        local_panel(cfg, Y, Xtrue, sensK, CORR(i,:), methodNames, ...
                    find(panelIdx == i, 1));
    end

    if mod(i, 25) == 0 || i == N
        fprintf('    %d/%d samples (%.0f s elapsed)\n', i, N, toc);
    end
end

meanRMSE = mean(RMSE, 1, 'omitnan')';
meanCORR = mean(CORR, 1, 'omitnan')';
nValid   = sum(~isnan(RMSE), 1)';

T = table(methodNames(:), meanRMSE, meanCORR, nValid, ...
    'VariableNames', {'Method', 'Mean_RMSE', 'Mean_Corr', 'N_Samples'});
disp('=== Test-set summary ==='); disp(T);

writetable(T, fullfile(cfg.outDir, 'summary_metrics.csv'));

Tper = table(names, 'VariableNames', {'File'});
for m = 1:M
    Tper.(['Corr_' methodNames{m}]) = CORR(:,m);
    Tper.(['RMSE_' methodNames{m}]) = RMSE(:,m);
end
writetable(Tper, fullfile(cfg.outDir, 'per_file_metrics.csv'));

fprintf('    saved summary_metrics.csv and per_file_metrics.csv\n');
end

% ------------------------------------------------------------------
function local_panel(cfg, Y, Xtrue, sensK, corrRow, methodNames, panelNo)
Xs = log_scale(Xtrue, cfg.logThreshold);
cl = log_clim(Xs);

fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [60 60 900 900]);
tiledlayout(fig, 2, 4, 'TileSpacing', 'compact', 'Padding', 'tight');

for m = 1:numel(Y)
    if isnan(corrRow(m))
        ttl = sprintf('%s (N/A)', methodNames{m});
    else
        ttl = sprintf('%s  r = %.2f', methodNames{m}, corrRow(m));
    end
    show_field(log_scale(Y{m}, cfg.logThreshold), sensK, cl, ttl);
end

show_field(Xs, [], cl, 'Ground truth');
cb = colorbar; cb.Layout.Tile = 'east';

save_fig(fig, cfg, sprintf('fig6_comparison_%d.png', panelNo));
close(fig);
end
