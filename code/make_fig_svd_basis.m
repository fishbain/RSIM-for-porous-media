function make_fig_svd_basis(cfg)
%MAKE_FIG_SVD_BASIS  Spatial basis learned by the RSIM operator.
%
%   Because the fully connected bias is frozen at zero and the network has no
%   nonlinearity, the trained model is exactly a linear operator W. Its left
%   singular vectors, reshaped to the grid, are the spatial basis the model
%   reconstructs in. This produces the basis montage, the singular-value
%   spectrum and the animated sweep through the basis.

if nargin < 1, cfg = rsim_config(); end
net = load_rsim_net(cfg);
W   = fc_weights(net);

[U, S, ~] = svd(W, 'econ');
K  = cfg.sensorNum;
H  = cfg.gridSize(1);
Wd = cfg.gridSize(2);

imgs = cell(1, K);
for i = 1:K
    imgs{i} = reshape(U(:,i), [Wd H])';   % depthToSpace 'crd' ordering
end
% Shared colour limits, used for the animated sweep only. The montage below
% autoscales each tile, as in the published figure: the modes differ a lot in
% amplitude and a common axis would wash the weaker ones out.
allVals = cell2mat(cellfun(@(A) A(:), imgs, 'UniformOutput', false));
lims    = [min(allVals(:)), max(allVals(:))];
if lims(2) <= lims(1), lims = lims(1) + [0 1]; end

% ---- Basis montage (each mode on its own colour axis) ----
cols = ceil(sqrt(K));
rows = ceil(K / cols);
fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [60 60 1300 900]);
tiledlayout(fig, rows, cols, 'Padding', 'compact', 'TileSpacing', 'compact');
for i = 1:K
    nexttile; imagesc(imgs{i}); axis image off;
end
save_fig(fig, cfg, 'fig4_svd_u_basis.png');
close(fig);

% ---- Singular values ----
fig = figure('Color', 'w', 'Visible', cfg.visible, 'Position', [80 80 700 480]);
plot(diag(S), 'o-', 'LineWidth', 1.4, 'MarkerSize', 5);
grid on; xlabel('Index'); ylabel('Singular value');
title('Singular values of the RSIM operator');
save_fig(fig, cfg, 'fig4_singular_values.png');
close(fig);

% ---- Animated sweep ----
gifFile = fullfile(cfg.outDir, 'fig4_u_basis.gif');
fh = [];
try
    fh = figure('Visible', 'off', 'Color', 'w');
    for i = 1:K
        imagesc(imgs{i}, lims); axis image off; colorbar;
        title(sprintf('U(:,%d)', i));
        drawnow;
        [im, map] = rgb_to_indexed(frame2im(getframe(fh)));
        if i == 1
            imwrite(im, map, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', 0.25);
        else
            imwrite(im, map, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', 0.25);
        end
    end
    fprintf('    saved fig4_u_basis.gif\n');
catch ME
    warning('make_fig_svd_basis:gif', 'GIF not written: %s', ME.message);
end
if ~isempty(fh) && isvalid(fh), close(fh); end
end
