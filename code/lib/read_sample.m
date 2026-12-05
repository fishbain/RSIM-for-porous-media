function [v, X, sensK] = read_sample(fpath, sensorNum, epsilon, sensorsOverride)
%READ_SAMPLE  Load one field and sample its sensors.
%
%   [v, X, sensK] = READ_SAMPLE(fpath, sensorNum, epsilon, sensorsOverride)
%     v      : sensorNum x 1 x 1 sensor vector (noisy if epsilon > 0)
%     X      : the full field, double, rows x cols
%     sensK  : sensorNum x 2 array of [row col] sensor pixels
%
%   sensorsOverride is optional; when given it replaces the sensor list
%   stored in the file (used by train_rsim when sensors are re-selected).

if nargin < 4, sensorsOverride = []; end

S = load(fpath);

% Resolve the field
if isfield(S, 'X')
    X = S.X;
else
    X = [];
    fn = setdiff(fieldnames(S), {'sensors', 'selectedPixels'});
    for k = 1:numel(fn)
        cand = S.(fn{k});
        if isnumeric(cand) && ismatrix(cand) && ~isvector(cand) && min(size(cand)) > 2
            X = cand; break;
        end
    end
    if isempty(X)
        error('read_sample:noField', 'No 2D field found in %s', fpath);
    end
end
X = double(X);

% Resolve the sensor list
if ~isempty(sensorsOverride)
    sens = sensorsOverride;
elseif isfield(S, 'sensors')
    sens = S.sensors;
elseif isfield(S, 'selectedPixels')
    sens = S.selectedPixels;
else
    error('read_sample:noSensors', 'No sensors/selectedPixels in %s', fpath);
end
sens = double(sens);

if size(sens, 2) < 2 || size(sens, 1) < sensorNum
    error('read_sample:tooFewSensors', ...
        'File %s holds %d sensors, %d requested.', fpath, size(sens,1), sensorNum);
end

sensK = sens(1:sensorNum, 1:2);
if any(sensK(:,1) < 1) || any(sensK(:,2) < 1) || ...
   any(sensK(:,1) > size(X,1)) || any(sensK(:,2) > size(X,2))
    error('read_sample:sensorsOutOfRange', 'Sensor indices out of range in %s', fpath);
end

lin = sub2ind(size(X), sensK(:,1), sensK(:,2));
v   = X(lin);

if epsilon > 0
    v = v + epsilon * randn(sensorNum, 1) .* v;   % multiplicative Gaussian noise
end

v = reshape(v, [sensorNum 1 1]);
end
