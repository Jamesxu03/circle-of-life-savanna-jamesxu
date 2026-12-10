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
| `02_M1_herd.nb` | 4 | `F3_lineage`, `F4_M1_hopf` | `M1_amplitude` | 7 s |
| `03_M2_pride.nb` | 5 | `M2_attractor`, `M2_series`, `M2_poincare`, `F5_M2_enrichment`, `F6_chaos_measured` | `F5_inset_nullcline`, `M2_eigenvalue` | 2.5 min |
| `04_M3_circle.nb` | 6 | `F9_M3_nutrient_return` | | 1.7 min |
| `05_interventions.nb` | 7 | `F7_poaching`, `F7b_herd_indicator`, `F7c_poaching_loop`, `F7e_reintroduction`, `F8_design_chart`, scoreboard (fast grazer), reintroduction shares | `F7d_culling`, `poaching_sweep.gif`, interactive model | 6.5 min |
| `06_robustness.nb` | 8 and 9 | `R23_slow_grazer`, scoreboard (slow grazer), interference test and its scoring, solver-tolerance table, `V1_verification` | `R1_threshold_ensemble`, `R2_slow_grazer_enrichment`, `R3_slow_grazer_poaching` | 7 min |

Figure 1 of the report (the system diagram) is drawn in the LaTeX source.

The notebooks score 200 parameter draws so that they run in minutes. The scoreboard in the report uses 2,000 draws: `_build/scoreboard_run.wl` reads the scoreboard cell from notebook 06, runs it with 2,000 draws for both columns (about five minutes) and writes `_build/scoreboard_2000.txt`.

The section "Interactive" of notebook 05 is a `Manipulate` with sliders for pasture richness, poaching and culling.

## What was checked

- Every code cell was evaluated in the Wolfram 15.0.1 kernel from a script (`_build/test.wl`), one cell at a time, with no messages.
- The figures in `figures/` are the ones those runs exported.
- `_build/check_numbers.wl` recomputes 21 of the report's numbers (thresholds, the unmanaged mean, the cull's effect on the attractor) and checks each against the value quoted, within a tolerance; it also checks that each simulated run reaches its end time. It exits with status 1 if any check fails. Run it from this folder with `wolframscript -file _build/check_numbers.wl`; all checks pass.
- `_build/sensitivity.wl` (about 40 s) tests the scoring: averaging windows of 300, 500 and 1,000 units, holds of 3,000 and 6,000, 20 starting phases, a longer transient, and the herd indicator's lead time under slowly rising poaching with and without a noisy yearly count.
- `_build/sensitivity2.wl` (about 25 s): tighter solver goals, false alarms of a noisy herd count, the herd indicator under a sudden jump in poaching (first alarm against the time the lions fall below the bar), cycle statistics on the slow reserve, and the M3 nutrient return scored over 194 draws.
- The `Manipulate` was rendered at three slider settings by a script and then used by hand on screen; `figures/manipulate.jpg` is a screenshot of it (shown in section 7 of the report).

## `_build/`

The notebooks are generated from text sources, which are easier to diff than `.nb` files. `src/*.txt` are the sources (`#% Style` marks a cell), `make_json.py` converts them to JSON, `build.wl` writes the `.nb` files, and `test.wl <name>` evaluates one notebook's code cells in the kernel and prints each result (from the repository root: `wolframscript -file _build/test.wl 03_M2_pride`). A fresh clone of the repository ran all six this way with no messages.

`build_evaluated.wl NAME` (for example `wolframscript -file _build/build_evaluated.wl 05_interventions`, run from the repository root after `make_json.py`) evaluates every code cell of one notebook in a plain kernel and writes `NAME.nb` with its outputs, print lines and messages saved. It is what produced the committed `.nb` files; `build.wl` writes the same notebooks without outputs. `baseline_failures.wl` regenerates the three baseline failures described in the caption of the scoreboard table (draw 457 of the fast column, draws 215 and 1730 of the slow column) from the same seed, without rerunning the 2,000-draw scoreboard.

## Where each quoted number is computed

Each row gives a number as the report quotes it, the notebook that computes it and the title of the section that holds the cell.

| Number as quoted in the report | Notebook | Section of the notebook |
|---|---|---|
| Lions regrow from a trace above the bar of 4.53 only below q of about 0.00104 (runs of 400,000 units) | `05_interventions` | Reintroduction (first of the two added cells) |
| A cull of c = 0.2 takes mean lions from 9.06 to 7.1, mean grass from 0.75 to 0.80, lowest grass from 0.15 to 0.56, highest herd from 0.43 to 0.25 and mean herd from 0.14 to 0.13 | `05_interventions` | Final mean lions for four (kappa, c) pairs, the added cell |
| Every release establishes only from about q = 0.0010 down (a release of 4 never does at 0.0012); at q = 0.002 none establishes for z0 up to 6 or at 12, and 43% at 8 or 9 | `05_interventions` | Reintroduction (the original release table at q = 0.002 and the added table at q = 0.0008 to 0.0013) |
| Largest Lyapunov exponent 0.007 at kappa = 1, seven runs spanning 0.0062 to 0.0072 | `03_M2_pride` | The chaos is measured (F6), seven-run cell |
| Lion cycle of 131 time units; Poincaré section from a run of 30,000 units | `03_M2_pride` | A Poincaré section and return map |
| At kappa = 1.20, grass minimum 0.0005 on the lion-poor attractor against 0.23 on the lion-rich one | `03_M2_pride` | Grass minimum on the two attractors |
| Grass falls to 0.04% of capacity every 20 time units at kappa = 1 in M1 | `02_M1_herd` | The limit cycle at kappa = 1 |
| Mean herd 0.138; z* = 9.8 unpoached and 9.1 at q_H; herd equilibrium from 0.125 to 0.249 | `05_interventions` | The herd indicator |
| At q = 0.006 all or nothing; at kappa = 1.25 lions average 8 over three lifetimes and then fall to 2 | `05_interventions` | The requirement and the scoreboard |
| Slow grazer: lions highest between kappa of about 1.2 and 1.5, falling to zero near 7.6 | `06_robustness` | (b) Slower grazers: enrichment |
| Slow grazer: lions lost near q = 0.018 | `06_robustness` | (b) Slower grazers: poaching |
| Slow grazer's unmanaged herd falls to 2e-11 against 0.015 for the fast grazer | `06_robustness` | Scoreboard with a slower grazer |
| A fixed cull of 0.2 fails the requirement in every draw of the slow reserve | `06_robustness` | Scoreboard with a slower grazer |
| Lions' minimum 1e-73 at w = 0, 1e-17 at w = 0.5, 1e-7 at w = 1; stable for 2.0 < w < 15.6 | `06_robustness` | The sourced clocks; Predator interference at the sourced clocks |
| E-folding time near 10,000 units at kappa = 1.35; default solver stops near t = 100,000 | `06_robustness` | Two traps: run length and stiffness |
| Baseline fails in 1 of 1,909 fast draws (draw 457) and 2 of 2,000 slow draws (215 and 1730) | `_build/baseline_failures.wl` | Reads the scoreboard cell of notebook 06 |
| Scoreboard shares (Table 4), 91 fast draws excluded, slow share at kappa = 1.15 of 1,999 of 2,000 | `_build/scoreboard_run.wl` | Writes `_build/scoreboard_2000.txt` |
| Herd indicator under slow ramps: alarm at q of about 0.0013, leads of 118, 207 and 382 years; noise-free cycle mean never passes the threshold unpoached (highest 0.153) | `_build/sensitivity.wl` | Lead time of the herd indicator |
| Noisy yearly count: false alarm in all 200 trials, median 9 years; log-normal error factor has mean 1.02 | `_build/sensitivity2.wl` | (B) |
| Jump to q = 0.007: lions below the bar at t = 111, first alarm at t = 130; at q = 0.006, 16 of 20 phases lose the pride 1 to 15 years after the first alarm, and the alarm fires in all 4 phases that keep it | `_build/sensitivity2.wl` | (C) |
| Nutrient return at rho = 1 over 194 draws: 75% of draws meet the requirement for m = 0.1 and 62% for m = 10 | `_build/sensitivity2.wl` | (E) |

## Use of generative AI

Generative AI was used in two ways in this coursework. First, it was used as a coding copilot while I wrote the simulation code, mainly to help debug errors. Second, it was used as a writing assistant to make the report clearer and more coherent: it helped shorten the abstract and correct grammar. I designed the model, ran the simulations and interpreted the results myself, and I checked and edited all AI-assisted code and text before including it.
