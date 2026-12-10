(* Regenerate only the baseline failures named in the caption of Table 4 (the scoreboard of the report),
   without rerunning the 2,000-draw scoreboard. Run from the circle-of-life folder:
     wolframscript -file _build/baseline_failures.wl
   scoreColumn (notebook 06, cell SCOREBOARD-DEFINITIONS) calls SeedRandom[2026] and then makes its draws one after
   another with a single RandomReal call each, so the first n draws of a 2,000-draw run are the same as an n-draw run.
   This script makes the draws up to the last index it needs, with exactly that expression, and scores only the listed
   ones with the scoreboard's own functions (unmanagedL, holdMean, meetsL), which it reads from the same cell.
   Fast column: draw 457 (the literature set). Slow column: draws 215 and 1730 (slow[4]).
   For each draw it prints the draw's unmanaged mean, half of it (the bar), the final-500 mean of the 3,000-unit hold
   under no intervention, whether that meets the requirement, and the lions' means over successive 500-unit windows
   of a 12,000-unit unmanaged run (to show whether the pride is dying out or the cycle is long against the window). *)
Get["00_common.wl"];   (* clears Global`, so everything below is defined afterwards *)
defs = SelectFirst[Import["_build/json/06_robustness.json", "RawJSON"], #[[1]] === "Input" && StringContainsQ[#[[2]], "SCOREBOARD-DEFINITIONS"] &];
ToExpression[defs[[2]]];

bfCases = {{"fast column (literature set)", pars, {457}}, {"slow column (slow[4])", slow[4], {215, 1730}}};

Do[Module[{label = cs[[1]], centre = cs[[2]], idx = cs[[3]], dr, ums},
  SeedRandom[2026];
  dr = Table[Thread[Keys[centre] -> (Values[centre] RandomReal[{0.8, 1.2}, Length[centre]])], Max[idx]];   (* as in scoreColumn *)
  Print[label];
  Do[Module[{pp = dr[[i]], um, hold3000, uu, mm, wins = {}},
     um = unmanagedL[pp];
     hold3000 = Last[holdMean[um["state"], 0, 1, 3000., 500., pp]];
     uu = um["state"]; Do[{uu, mm} = holdMean[uu, 0, 1, 500., 500., pp]; AppendTo[wins, mm], {24}];
     Print["  draw ", i, ": has a pride unmanaged ", um["pride"], "; unmanaged mean ", Round[um["mean"], 0.0001], "; bar (half) ", Round[um["mean"]/2, 0.0001],
      "; final-500 mean of the 3,000-unit hold ", Round[hold3000, 0.0001], "; meets the requirement ", meetsL[um, 1, 0, 0, pp]];
     Print["    500-unit window means over 12,000 units: ", ToString[Round[wins, 0.001], InputForm]]], {i, idx}]],
 {cs, bfCases}];
