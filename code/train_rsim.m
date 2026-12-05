function net = train_rsim(cfg, dataDir, sensorNum)
%TRAIN_RSIM  Retrain the RSIM operator (optional, not needed for the figures).
%
%   net = TRAIN_RSIM(cfg)                  trains on the bundled samples
%   net = TRAIN_RSIM(cfg, dataDir)         trains on any folder of .mat fields
%   net = TRAIN_RSIM(cfg, dataDir, K)      with K sensors instead of cfg.sensorNum
%
%   The network is exactly the one used in the manuscript:
%
%       imageInputLayer([K 1 1], 'Normalization', 'none')
%       fullyConnectedLayer(prod(gridSize))   bias frozen at zero
%       depthToSpace2dLayer(gridSize, 'Mode', 'crd')
%       regressionLayer
%
%   With the bias frozen and no nonlinearity anywhere, the trained model is a
%   linear operator, which is what makes the SVD basis in fig4 meaningful.
%
%   The trained network is written to output/rsim_net_<K>sensors_retrained.mat
%   together with the split indices, so a retrained run can be evaluated by
%   pointing cfg.netFile at it.
%
%   NOTE: the samples bundled with this package are the held-out TEST split of
%   the shipped network (449 fields). They are enough to demonstrate that
%   training runs end to end, but not to reproduce the published accuracy.
%   For that, point dataDir at the full 2243-field "Var 3 mat" tree.

if nargin < 1 || isempty(cfg), cfg = rsim_config(); end
if nargin < 2 || isempty(dataDir), dataDir = cfg.sampleDir; end
if nargin < 3 || isempty(sensorNum), sensorNum = cfg.sensorNum; end

if strcmp(dataDir, cfg.sampleDir)
    warning('train_rsim:demoData', ...
        ['Training on the bundled test split (%d fields). This is a smoke test, ' ...
         'not a reproduction of the published accuracy.'], numel(rsim_files(cfg)));
end

tcfg = cfg;
tcfg.sampleDir = dataDir;
tcfg.sensorNum = sensorNum;

rng(cfg.rngSeed);

files = rsim_files(tcfg);
fprintf('    %d candidate files in %s\n', numel(files), dataDir);

% Keep only files that carry a field and at least sensorNum in-range sensors
valid = false(numel(files), 1);
for i = 1:numel(files)
    try
        read_sample(files{i}, sensorNum, 0);
        valid(i) = true;
    catch
        valid(i) = false;
    end
end
files = files(valid);
fprintf('    %d files usable with %d sensors\n', numel(files), sensorNum);
if isempty(files)
    error('train_rsim:noData', 'No usable files in %s', dataDir);
end

ds = rsim_datastore(tcfg, [], 2);   % trainNetwork wants {predictor, response}
ds.Files = files;

N       = numel(files);
idx     = randperm(N);
splits  = cfg.train.splits;
nTrain  = round(splits(1) * N);
nVal    = round(splits(2) * N);
trainId = idx(1:nTrain);
valId   = idx(nTrain+1 : nTrain+nVal);
testId  = idx(nTrain+nVal+1 : end);

trainData = subset(ds, trainId);
valData   = subset(ds, valId);
testData  = subset(ds, testId); %#ok<NASGU>

nOut = prod(cfg.gridSize);
layers = [
    imageInputLayer([sensorNum 1 1], 'Name', 'imageinput', 'Normalization', 'none')
    fullyConnectedLayer(nOut, 'Name', 'fc', 'BiasLearnRateFactor', 0, 'Bias', zeros(nOut,1))
    depthToSpace2dLayer(cfg.gridSize, 'Name', 'depthToSpace', 'Mode', 'crd')
    regressionLayer('Name', 'regressionoutput')
];

options = trainingOptions('adam', ...
    'MaxEpochs',           cfg.train.maxEpochs, ...
    'MiniBatchSize',       cfg.train.miniBatchSize, ...
    'ValidationData',      valData, ...
    'ValidationPatience',  cfg.train.valPatience, ...
    'Shuffle',             'every-epoch', ...
    'LearnRateSchedule',   'piecewise', ...
    'InitialLearnRate',    cfg.train.initLR, ...
    'LearnRateDropPeriod', max(1, round(cfg.train.maxEpochs/5)), ...
    'LearnRateDropFactor', 0.5, ...
    'L2Regularization',    1e-4, ...
    'Verbose',             true, ...
    'OutputNetwork',       'best-validation-loss');

net = trainNetwork(trainData, layers, options);

outFile = fullfile(cfg.outDir, sprintf('rsim_net_%dsensors_retrained.mat', sensorNum));
save(outFile, 'net', 'trainId', 'valId', 'testId', 'files', 'sensorNum');
fprintf('    saved %s\n', outFile);
end
