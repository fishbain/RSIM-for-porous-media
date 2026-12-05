function files = rsim_files(cfg)
%RSIM_FILES  Sorted list of every bundled sample .mat file.
d = dir(fullfile(cfg.sampleDir, '**', '*.mat'));
d = d(~[d.isdir]);
if isempty(d)
    error('rsim_files:noData', 'No .mat samples found under %s', cfg.sampleDir);
end
files = fullfile({d.folder}, {d.name});
files = sort(files(:));
end
