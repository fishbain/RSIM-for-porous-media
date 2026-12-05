%RUN_ALL  Regenerate one sample of every manuscript figure, plus the evaluation.
%
%   Open MATLAB, cd into this folder, and run:
%       run_all
%
%   Everything is written to output/. Nothing is interactive and no path
%   needs to be edited. Expect roughly 5 to 15 minutes, almost all of it in
%   the evaluation step (IDW and kriging are the slow parts).

clear; clc; close all;
cfg = rsim_config();

fprintf('RSIM publication package\n');
fprintf('  package root : %s\n', cfg.root);
fprintf('  output       : %s\n\n', cfg.outDir);

t0 = tic;

fprintf('[1/6] Entropy map and sensor placement ...\n');
make_fig_entropy_sensors(cfg);

fprintf('[2/6] Montage of example concentration fields ...\n');
make_fig_field_montage(cfg);

fprintf('[3/6] RSIM prediction panels ...\n');
make_fig_rsim_panels(cfg);

fprintf('[4/6] SVD basis of the learned operator ...\n');
make_fig_svd_basis(cfg);

fprintf('[5/6] Accuracy versus number of sensors ...\n');
make_fig_sensor_sweep(cfg);

fprintf('[6/6] Evaluation: RSIM against the baselines ...\n');
evaluate_methods(cfg);

fprintf('\nDone in %.1f s. All outputs are in:\n  %s\n', toc(t0), cfg.outDir);
