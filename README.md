# Circle of life — notebook skeleton

A runnable starting point for the coursework notebooks, laid out as in §11 of `../ASSIGNMENT_PLAN.md`. It is scaffolding, not a submission: every notebook has section headings, prompts where your explanation goes ("Your notes: …"), and code for each figure.

## How to run

1. Open a notebook in Wolfram (15.0.1 was used). Keep `00_common.wl` in the same folder.
2. Evaluation → Evaluate Notebook. The first cell sets the working directory to the notebook's folder and loads `00_common.wl`.
3. The last cell of each notebook exports its figures to `figures/`.

Each notebook is independent: it reloads `00_common.wl`, which clears all global definitions first.

## What makes what

| Notebook | Report section | Figures exported | Run time |
|---|---|---|---|
| `01_M0_pasture.nb` | 3 | `F2_M0_bifurcation_and_hysteresis`, `M0_cut_comparison` | 5 s |
| `02_M1_herd.nb` | 4 | `F3_lineage`, `F4_M1_hopf`, `M1_amplitude` | 5 s |
| `03_M2_pride.nb` | 5 | `F5_M2_enrichment`, `F5_inset_nullcline`, `F6_chaos_measured`, `M2_attractor`, `M2_series`, `M2_eigenvalue`, `M2_poincare` | 3.5 min |
| `04_M3_circle.nb` | 6 | `F9_M3_nutrient_return` | 2 min |
| `05_interventions.nb` | 7 | `F7_poaching`, `F7b_herd_indicator`, `F7c_poaching_loop`, `F7d_culling`, `F8_design_chart`, `poaching_sweep.gif`; scoreboard table; `Manipulate` | 3 min |
| `06_robustness.nb` | 8 | `R1_threshold_ensemble`, `R2_slow_grazer_enrichment`, `R3_slow_grazer_poaching` | 8 min (the fine poaching sweep is 4.5 of them) |

F1 (the systems diagram) is drawn by hand or in a vector tool; it is not in any notebook.

## What has been checked, and what has not

- Every code cell was evaluated in the Wolfram 15.0.1 kernel from a script (`_build/test.wl`), one cell at a time, with no messages. The numbers agree with the plan.
- All six notebooks were then opened in a Wolfram front end by a script and evaluated from top to bottom: no messages, and all 22 figure files written (rerun after the last corrections).
- The `Manipulate` in notebook 05 was rendered at three slider settings and reopened in a fresh kernel, where it drew the same picture (`_build/test_out/small_manip_*.png`). The animation is a 43-frame GIF; one frame was looked at (`_build/test_out/gif_frame.png`).
- **Not done:** nobody has moved a slider by hand or watched the notebooks evaluate on screen. Open `05_interventions.nb`, evaluate it, and drag the three sliders once.
- Defaults are chosen for speed (200 parameter draws, 300 ensemble draws). Quote shares in the report from 2,000 draws; the cell comments say where to change the number.

## Read this before you use it

A simulated marker who saw these notebooks pointed out that the plan and this skeleton together do most of the assessed work: the model, the analysis, the code and the working figures. Read `../ASSIGNMENT_PLAN.md` §16.4 and settle with the department's rule and the lecturer how much of this you may use and how to declare it, before building on it.

The text cells are questions, not answers. Two things the plan asks for are deliberately not here, for you to build: a scoreboard column for a slow grazer, and a run with predator interference at the sourced clocks (plan §13).

## Before submitting

- Replace every prompt with your own explanation, or delete it.
- Restyle the figures to the plan's §9 conventions and your own taste; these are working renderings.
- Delete `_build/` (the tooling that generated and tested the notebooks) or keep it out of the submitted repository.
- Quit Kernel, Evaluate Notebook, and confirm every figure regenerates.
- State in the AI-use statement that the notebook skeleton and its code were generated with an AI assistant and say what you changed. Check the department's rule first.

## `_build/`

`src/*.txt` are the notebook sources (`#% Style` marks a cell). `make_json.py` converts them to JSON, `build.wl` writes the `.nb` files, `test.wl <name>` evaluates one notebook's code cells in the kernel and saves any graphics to `test_out/`.
