# Cliffs in the Circle of Life

Coursework for DESE71019 Modelling and Simulation (Imperial College London, 2026/27), theme "Circle of Life in the Animal Kingdom".

A fenced reserve is modelled as a three-level food chain: grass, grazers and lions (the Hastings–Powell model). The manager has three dials: pasture richness, poaching and culling. Each intervention is scored against one requirement, that the lion pride survives in at least 95% of parameter sets drawn within ±20% of the nominal values.

The report is `report/report.tex` (compile with pdfLaTeX and BibTeX; figures are read from `figures/`).

## How to run

1. Open a notebook in Wolfram (15.0.1 was used). Keep `00_common.wl` in the same folder.
2. Evaluation → Evaluate Notebook. The first cell sets the working directory to the notebook's folder and loads `00_common.wl`.
3. The last cell of each notebook exports its figures to `figures/`.

Each notebook is independent: it reloads `00_common.wl`, which clears all global definitions first.

## What makes what

| Notebook | Report section | Report figures and tables | Other output | Run time |
|---|---|---|---|---|
| `01_M0_pasture.nb` | 3 | `F2_M0_bifurcation_and_hysteresis` | `M0_cut_comparison` | 5 s |
| `02_M1_herd.nb` | 4 | `F3_lineage`, `F4_M1_hopf` | `M1_amplitude` | 5 s |
| `03_M2_pride.nb` | 5 | `M2_attractor`, `M2_series`, `M2_poincare`, `F5_M2_enrichment`, `F6_chaos_measured` | `F5_inset_nullcline`, `M2_eigenvalue` | 2 min |
| `04_M3_circle.nb` | 6 | `F9_M3_nutrient_return` | | 1.5 min |
| `05_interventions.nb` | 7 | `F7_poaching`, `F7b_herd_indicator`, `F7e_reintroduction`, `F8_design_chart`, scoreboard (fast grazer), reintroduction shares | `F7c_poaching_loop`, `F7d_culling`, `poaching_sweep.gif`, interactive model | 5 min |
| `06_robustness.nb` | 8 and 9 | `R23_slow_grazer`, scoreboard (slow grazer), interference test and its scoring, solver-tolerance table, `V1_verification` | `R1_threshold_ensemble`, `R2_slow_grazer_enrichment`, `R3_slow_grazer_poaching` | 7 min |

Figure 1 of the report (the system diagram) is drawn in the LaTeX source.

The notebooks score 200 parameter draws so that they run in minutes. The scoreboard in the report uses 2,000 draws: `_build/scoreboard_run.wl` reads the scoreboard cell from notebook 06, runs it with 2,000 draws for both columns (about five minutes) and writes `_build/scoreboard_2000.txt`.

The section "Interactive" of notebook 05 is a `Manipulate` with sliders for pasture richness, poaching and culling.

## What was checked

- Every code cell was evaluated in the Wolfram 15.0.1 kernel from a script (`_build/test.wl`), one cell at a time, with no messages.
- The figures in `figures/` are the ones those runs exported.
- The `Manipulate` was rendered at three slider settings by a script. It has not been tested by hand on screen.

## `_build/`

The notebooks are generated from text sources, which are easier to diff than `.nb` files. `src/*.txt` are the sources (`#% Style` marks a cell), `make_json.py` converts them to JSON, `build.wl` writes the `.nb` files, and `test.wl <name>` evaluates one notebook's code cells in the kernel.

## Use of generative AI

The code, the notebooks, the figures and the first draft of the report were produced with a generative AI assistant (Claude, by Anthropic). The report's last section states what the assistant did and what the author did, and the commit messages record which files it generated.
