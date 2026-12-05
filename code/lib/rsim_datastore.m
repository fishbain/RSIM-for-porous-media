function ds = rsim_datastore(cfg, sensorsOverride, nOut)
%RSIM_DATASTORE  fileDatastore over the bundled samples.
%
%   ds = RSIM_DATASTORE(cfg)                        read -> {v, X, sensK}
%   ds = RSIM_DATASTORE(cfg, sensorsOverride)       ditto, with given sensors
%   ds = RSIM_DATASTORE(cfg, sensorsOverride, 2)    read -> {v, X}
%
%   nOut = 2 is the form trainNetwork expects: column 1 predictors, column 2
%   responses, and it is what train_rsim uses. nOut = 3 additionally returns
%   the sensor pixel coordinates; nothing in this package uses it, because the
%   figure and evaluation code calls read_sample directly, but it is kept for
%   callers that want the datastore interface with the overlay coordinates.
%   The default is 3.

if nargin < 2, sensorsOverride = []; end
if nargin < 3 || isempty(nOut), nOut = 3; end
if ~ismember(nOut, [2 3])
    error('rsim_datastore:badNOut', 'nOut must be 2 or 3.');
end

K        = cfg.sensorNum;
epsNoise = cfg.epsilon;
fcn      = @(f) local_read(f, K, epsNoise, sensorsOverride, nOut);

ds = fileDatastore(cfg.sampleDir, 'IncludeSubfolders', true, ...
    'FileExtensions', '.mat', 'ReadFcn', fcn);
ds.Files = rsim_files(cfg);
end

function out = local_read(fpath, K, epsNoise, sensorsOverride, nOut)
[v, X, sensK] = read_sample(fpath, K, epsNoise, sensorsOverride);
if nOut == 2
    out = {v, X};
else
    out = {v, X, sensK};
end
end
