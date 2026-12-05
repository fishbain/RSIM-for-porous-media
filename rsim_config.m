function cfg = rsim_config()
%RSIM_CONFIG  Central configuration for the RSIM porous-media publication package.
%
%   cfg = RSIM_CONFIG() returns a struct with every path and parameter used by the
%   figure and evaluation scripts. All paths are resolved relative to the
%   location of this file, so the package can be moved or renamed freely and
%   no path has to be edited by hand.
%
%   Calling RSIM_CONFIG also adds code/ and code/lib/ to the MATLAB path and
%   creates the output/ directory if it does not exist.

here = fileparts(mfilename('fullpath'));

% ---- Paths (never edit these; they follow the package) ----
cfg.root      = here;
cfg.codeDir   = fullfile(here, 'code');
cfg.libDir    = fullfile(here, 'code', 'lib');
cfg.dataDir   = fullfile(here, 'data');
cfg.sampleDir = fullfile(cfg.dataDir, 'samples');
cfg.netFile   = fullfile(cfg.dataDir, 'rsim_net_30sensors.mat');
cfg.sweepFile = fullfile(cfg.dataDir, 'sensor_sweep.csv');
cfg.outDir    = fullfile(here, 'output');

addpath(cfg.root, cfg.codeDir, cfg.libDir);
if ~exist(cfg.outDir, 'dir'), mkdir(cfg.outDir); end

% ---- Model and data parameters (must match the shipped network) ----
cfg.sensorNum = 30;          % K, sensors used by data/rsim_net_30sensors.mat
cfg.gridSize  = [300 120];   % rows x cols of every concentration field
cfg.epsilon   = 0.1;         % multiplicative sensor-noise factor used in training
cfg.rngSeed   = 0;           % fixes the noise draw and every sample choice

% ---- Sensor placement (entropy figure) ----
cfg.entropyBins = 64;        % histogram bins for the per-pixel entropy
cfg.minDistH    = 20;        % minimum horizontal spacing between sensors
cfg.minDistV    = 20;        % minimum vertical spacing between sensors

% ---- Display ----
cfg.logThreshold = 20;       % values below this are zeroed before log10
cfg.montageCount = 8;        % fields in the 2x4 montage
cfg.numPanels    = 3;        % RSIM prediction panels to export
cfg.numComparePanels = 3;    % method-comparison panels to export
cfg.resolution   = 300;      % dpi for exported PNGs
cfg.visible      = 'off';    % set to 'on' to watch the figures being built

% ---- Evaluation ----
cfg.usePyKrige = true;       % try the PyKrige baselines; silently skipped if absent

% ---- Optional retraining (train_rsim.m only) ----
cfg.train.maxEpochs     = 300;
cfg.train.miniBatchSize = 128;
cfg.train.valPatience   = 50;
cfg.train.initLR        = 1e-1;
cfg.train.splits        = [0.7 0.1 0.2];
end
