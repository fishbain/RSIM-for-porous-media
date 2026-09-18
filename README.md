# RSIM for porous media: reproducible figure and evaluation package

Self-contained MATLAB package that regenerates a sample of every figure in the
manuscript, plus the full method evaluation, from the data bundled here.

Nothing is interactive, no path has to be edited, and every output lands in
`output/`.

```matlab
cd('.../4publication')
run_all
```

---

## 1. Requirements

| Requirement | Needed for | Mandatory |
|---|---|---|
| MATLAB R2021a or newer | everything (`depthToSpace2dLayer` was introduced in R2021a) | yes |
| Deep Learning Toolbox | loading and running the trained network, `train_rsim` | yes |
| MATLAB R2021b or newer | the two kriging baselines only (`pyrun` was introduced in R2021b) | no |
| Python with PyKrige, wired up through `pyenv` | the Universal and Ordinary Kriging baselines | no |

If PyKrige is not reachable, or MATLAB is older than R2021b, `evaluate_methods`
warns once, leaves the UK and OK columns as `NaN`, and everything else runs
normally. No other toolbox is required: the montage is built with `tiledlayout`
rather than `montage`, and the animated GIF quantises colours with a small
helper rather than `rgb2ind`, so the Image Processing Toolbox is not needed
anywhere.

Runtime for `run_all` on a laptop: roughly 5 minutes without kriging, 15 to 30
minutes with it. The evaluation dominates; IDW and kriging are the slow parts.

---

## 2. What is in the package

```
4publication/
├── README.md              <- this file
├── run_all.m              <- master script: every figure plus the evaluation
├── rsim_config.m          <- all paths and parameters, resolved automatically
├── code/
│   ├── make_fig_entropy_sensors.m    Figure 1
│   ├── make_fig_field_montage.m      Figure 2
│   ├── make_fig_rsim_panels.m        Figure 3
│   ├── make_fig_svd_basis.m          Figure 4
│   ├── make_fig_sensor_sweep.m       Figure 5
│   ├── evaluate_methods.m            Figure 6 + the metrics tables
│   ├── train_rsim.m                  optional retraining
│   └── lib/                          shared helpers
├── data/
│   ├── samples/                      449 concentration fields (.mat)
│   ├── rsim_net_30sensors.mat        the trained RSIM network
│   ├── sensor_sweep.csv              recorded accuracy versus sensor count
│   └── test_files.txt                record of which files these are
└── output/                           everything generated lands here
```

### The bundled data

`data/samples/` holds **the exact held-out test split of the shipped network**:
449 of the 2243 fields of the `Var 3` dataset, in their original folder
structure (`<bin>/<pulse type>/<N>/`). Each `.mat` carries two variables:

- `X`: the concentration field, 300 rows x 120 columns, `uint16`
- `sensors`: 30 x 2 array of `[row col]` sensor pixels, entropy-ranked

`data/test_files.txt` records which 449 files these are, for provenance. The
code does not read it: it globs `data/samples/` directly, so the folder is the
single source of truth.

Because these are the held-out samples, the numbers that `evaluate_methods`
prints are directly comparable to the ones reported in the manuscript. The
network never saw any of them during training.

`data/rsim_net_30sensors.mat` is the 30-sensor network from the reference run
(`epsilon = 0.1`, 300 epochs, mini-batch 128, initial learn rate 0.1, split
0.7/0.1/0.2). Its sensor set is the one stored in the sample files, so the two
are guaranteed consistent.

---

## 3. Running it

### Everything at once

```matlab
cd('.../4publication')
run_all
```

### One figure at a time

Each step is an ordinary function that takes the config struct, so any of them
can be run on its own:

```matlab
cfg = rsim_config();

make_fig_entropy_sensors(cfg);   % Figure 1
make_fig_field_montage(cfg);     % Figure 2
make_fig_rsim_panels(cfg);       % Figure 3
make_fig_svd_basis(cfg);         % Figure 4
make_fig_sensor_sweep(cfg);      % Figure 5
T = evaluate_methods(cfg);       % Figure 6 and the metrics tables
```

`rsim_config` resolves every path from its own location, adds the package
folders to the MATLAB path, and creates `output/`. There is no path to edit
anywhere in the package, and it can be moved, renamed or copied to another
machine as is.

### Changing a setting

`run_all` always uses the defaults. To change anything, get a config, edit the
field and call the steps yourself:

```matlab
cfg = rsim_config();
cfg.visible  = 'on';    % watch the figures being built
cfg.epsilon  = 0;       % noise-free sensors
make_fig_rsim_panels(cfg);
evaluate_methods(cfg);
```

---

## 4. The figures

| Output file | Figure | What it shows |
|---|---|---|
| `fig1_entropy_map_sensors.png` | 1 | Per-pixel Shannon entropy across all bundled fields, hot colormap, with the 30 sensor positions overlaid |
| `fig2_field_montage.png` | 2 | Eight example concentration fields on the shared log10 scale |
| `fig3_rsim_panel_1..3.png` | 3 | Narrow strip of the input sensor vector, RSIM reconstruction with the sensors overlaid, ground truth, all on one colour axis |
| `fig4_svd_u_basis.png` | 4 | The 30 left singular vectors of the learned operator, reshaped to the grid: the spatial basis RSIM reconstructs in |
| `fig4_singular_values.png` | 4 | Singular-value spectrum of the same operator |
| `fig4_u_basis.gif` | 4 | Animated sweep through the basis |
| `fig5_sensor_sweep.png` | 5 | Mean correlation and mean RMSE against sensor count, K = 1 to 200 |
| `fig5_sensor_sweep_1to50.png` | 5 | The same restricted to K = 1 to 50, the regime used in the manuscript |
| `fig6_comparison_1..3.png` | 6 | RSIM against all six baselines plus ground truth, 2x4, log10 scale |

Side outputs, useful for checking or reusing intermediate results:

| Output file | Content |
|---|---|
| `entropy_map.mat` | the entropy map, the shipped sensor set, the re-selected sensor set |
| `sensors_selected.mat` | sensors re-derived from this entropy map, in the format the data files use |
| `summary_metrics.csv` | mean RMSE and mean correlation per method |
| `per_file_metrics.csv` | one row per sample, both metrics for all seven methods |

### Two notes on the figures

**Figure 1** recomputes the entropy map from the 449 bundled fields and re-runs
the greedy placement, then reports how many of the re-selected sensors coincide
with the shipped set. The overlay uses the **shipped** sensors, because those
are the ones the network was trained on. A perfect match is not expected: the
published selection was made over all 2243 fields, this one over the 449
bundled ones.

**Figure 5** is plotted from `data/sensor_sweep.csv`, the recorded result of the
sweep, not recomputed. Each point needs its own trained network, and the
bundled fields carry 30 sensors, so sensor counts above 30 cannot be evaluated
from this package as shipped. `train_rsim` regenerates any single point; see
section 6. The step back at K = 60 is real and not an artifact: the minimum
sensor spacing was relaxed from 20 to 10 pixels above K = 50, which changes the
placement geometry.

---

## 5. The evaluation

```matlab
T = evaluate_methods(rsim_config());
```

Reconstructs every bundled field with seven methods and writes
`output/summary_metrics.csv`, `output/per_file_metrics.csv` and the comparison
panels.

| Method | Implementation |
|---|---|
| Linear | `scatteredInterpolant(..., 'linear', 'linear')` |
| Natural | `scatteredInterpolant(..., 'natural', 'linear')` |
| Nearest | `scatteredInterpolant(..., 'nearest', 'nearest')` |
| IDW | inverse distance weighting, exponent 2, Euclidean metric, no cutoff |
| UK | Universal Kriging, linear variogram, regional linear drift (PyKrige) |
| OK | Ordinary Kriging, linear variogram (PyKrige) |
| RSIM | the trained network |

**Metrics.** Correlation is the Frobenius cosine similarity between the
ground-truth and reconstructed fields after mean-centring both. RMSE is
computed on the same mean-centred fields. A method that fails on a sample
contributes `NaN` and is dropped from that method's mean only, and the
`N_Samples` column of the summary reports how many samples each mean is over.

Metrics are always computed on the raw linear values. The `log10` transform
appears only in the display path, never in a number.

**Sensor noise.** Every sensor reading is perturbed with multiplicative
Gaussian noise, `v = v + epsilon * randn .* v`, with `epsilon = 0.1`, matching
the training conditions of the shipped network. The draw is seeded per sample
(`rng(cfg.rngSeed + i)`), so repeated runs give identical numbers. Set
`cfg.epsilon = 0` for the noise-free case.

Expected result: RSIM reaches roughly 0.72 mean correlation and 5.4 mean RMSE,
against about 0.12 and 13.0 for the best classical method (IDW) on the same
fields.

> One number to be careful with when comparing against older logs: the original
> training script printed an RMSE computed on the **raw** fields, whereas the
> comparison script reports RMSE on the **mean-centred** fields. The two differ
> (5.90 against 5.39 for the reference run). This package reports the
> mean-centred version everywhere, which is the one in the manuscript tables.

---

## 6. Optional: retraining

```matlab
cfg = rsim_config();
net = train_rsim(cfg);                                  % smoke test, bundled data
net = train_rsim(cfg, '/path/to/Var 3 mat');            % full dataset, 30 sensors
net = train_rsim(cfg, '/path/to/Var 3 mat', 50);        % a different sweep point
```

The network is the one used in the manuscript:

```
imageInputLayer([K 1 1], 'Normalization', 'none')
fullyConnectedLayer(36000, 'BiasLearnRateFactor', 0, 'Bias', zeros(36000,1))
depthToSpace2dLayer([300 120], 'Mode', 'crd')
regressionLayer
```

with Adam, 300 epochs, mini-batch 128, initial learn rate 0.1 halved five times
over the run, `L2Regularization = 1e-4`, validation patience 50, and
`OutputNetwork = 'best-validation-loss'`.

The bias is frozen at zero and there is no nonlinearity anywhere, so the trained
model **is** a linear operator of size 36000 x K. That is what makes the SVD in
Figure 4 meaningful: the left singular vectors are the actual spatial basis the
reconstruction lives in.

The retrained network goes to `output/rsim_net_<K>sensors_retrained.mat`
together with its split indices. To evaluate it, point the config at it:

```matlab
cfg = rsim_config();
cfg.netFile = fullfile(cfg.outDir, 'rsim_net_30sensors_retrained.mat');
evaluate_methods(cfg);
```

Two constraints worth knowing:

1. **Training on the bundled samples is a smoke test only.** They are the
   449-field test split; the published accuracy needs the full 2243-field tree.
   `train_rsim` warns when it detects this.
2. **Sensor counts above 30 need re-selected sensors.** The bundled fields store
   30. To go higher, re-run the entropy selection on the full dataset and write
   the result back into the `.mat` files, exactly as `calc_entropy.m` does in the
   main code folder.

---

## 7. Configuration reference

Everything adjustable lives in `rsim_config.m`:

| Field | Default | Meaning |
|---|---|---|
| `sensorNum` | 30 | K, must match the loaded network |
| `gridSize` | `[300 120]` | field dimensions, must match the data and the network |
| `epsilon` | 0.1 | multiplicative sensor-noise factor |
| `rngSeed` | 0 | seeds the noise draw and every sample choice |
| `entropyBins` | 64 | histogram bins for the per-pixel entropy |
| `minDistH`, `minDistV` | 20, 20 | minimum sensor spacing for the greedy placement |
| `logThreshold` | 20 | values below this are zeroed before `log10` for display |
| `montageCount` | 8 | fields in the Figure 2 montage |
| `numPanels` | 3 | Figure 3 panels to export |
| `numComparePanels` | 3 | Figure 6 panels to export |
| `resolution` | 300 | dpi for exported PNGs |
| `visible` | `'off'` | set to `'on'` to watch the figures being built |
| `usePyKrige` | true | set false to skip the kriging baselines outright |
| `train.*` | see file | retraining hyperparameters |

Paths are derived from the location of `rsim_config.m` and are not meant to be
edited. The only path a user ever supplies is the optional `dataDir` argument
to `train_rsim`.

---

## 8. Differences from the working code folder

This package is a cleaned-up extract of the scripts in
`../cross_section_runs/`. The functional changes:

- **No hard-coded paths.** Everything resolves from the package location. The
  original `sort_by_VarX.m` carried an absolute Windows path, and the original
  training script carried several.
- **No dialogs.** `uigetdir`, `inputdlg`, `questdlg` and `uiputfile` are gone;
  every parameter comes from `rsim_config`. The package runs unattended.
- **No base-workspace coupling.** The original figure and comparison scripts
  expected `net`, `testData` and `trainData` to already exist in the base
  workspace. Here every step is a function that takes the config and loads what
  it needs.
- **No keyboard-driven selection.** The original panel and montage scripts
  required a human to press S, N, C or Q on each sample. Sample choice is now
  deterministic under `cfg.rngSeed`.
- **Nothing is deleted or overwritten.** The original `calc_entropy.m` rewrote
  every `.mat` file it scanned and deleted the ones it could not read, and
  `delete_files_that_Dont_start_with_X.m` deleted files outright. This package
  only ever writes into `output/`; `data/` is read-only in practice.
- **One display threshold.** The originals used three different thresholds in
  the `log10` display helper (0, 10 and 20) depending on the script, so figures
  were not strictly comparable. Here it is a single `cfg.logThreshold`.
- **The stray `n`** on line 65 of `compare2other_Methods_log10.m`, which made
  that script error on a clean run, is not carried over.
- **One fewer toolbox.** The montage uses `tiledlayout` instead of `montage`, so
  the Image Processing Toolbox is no longer required.

Behaviour that is deliberately unchanged: the network architecture and
hyperparameters, the noise model, the greedy entropy-based sensor placement, the
`log10` display transform, the metric definitions and the IDW and kriging
settings.
