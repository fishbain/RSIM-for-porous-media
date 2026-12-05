function W = fc_weights(net)
%FC_WEIGHTS  The fully connected weight matrix of an RSIM network.
%
%   Returns W of size prod(gridSize) x sensorNum. Because the layer's bias is
%   frozen at zero and the network has no nonlinearity, W is the complete
%   linear operator the model represents.

L = net.Layers;
idx = 0;
for i = 1:numel(L)
    if isa(L(i), 'nnet.cnn.layer.FullyConnectedLayer')
        idx = i; break;
    end
end
if idx == 0
    error('fc_weights:notFound', 'No fully connected layer in this network.');
end
W = double(L(idx).Weights);
end
