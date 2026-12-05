function outPath = save_fig(fig, cfg, name)
%SAVE_FIG  Export a figure into the package output folder.
if ~exist(cfg.outDir, 'dir'), mkdir(cfg.outDir); end
outPath = fullfile(cfg.outDir, name);
exportgraphics(fig, outPath, 'Resolution', cfg.resolution, 'BackgroundColor', 'w');
fprintf('    saved %s\n', name);
end
