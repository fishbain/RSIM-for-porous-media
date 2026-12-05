function net = load_rsim_net(cfg, netFile)
%LOAD_RSIM_NET  Load a trained RSIM network and check it matches cfg.
if nargin < 2 || isempty(netFile), netFile = cfg.netFile; end
if ~exist(netFile, 'file')
    error('load_rsim_net:missing', 'Network file not found: %s', netFile);
end
S = load(netFile);
if isfield(S, 'net')
    net = S.net;
else
    fn = fieldnames(S);
    net = S.(fn{1});
end

K = net.Layers(1).InputSize(1);
if K ~= cfg.sensorNum
    error('load_rsim_net:sensorMismatch', ...
        ['The network expects %d sensors but cfg.sensorNum is %d. ' ...
         'Set cfg.sensorNum to %d, or point cfg.netFile at a matching net.'], ...
         K, cfg.sensorNum, K);
end
end
