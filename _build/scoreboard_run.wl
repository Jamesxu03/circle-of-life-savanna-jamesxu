(* Scoreboard at many draws, both columns. Run from the circle-of-life folder:
     wolframscript -file _build/scoreboard_run.wl <nFast> <nSlow> <outfile>
   The definitions are read from the cell marked SCOREBOARD-DEFINITIONS in notebook 06 (so script and notebook cannot differ). *)
Get["00_common.wl"];   (* clears Global`, so read the arguments afterwards *)
args = Rest[$ScriptCommandLine];
nF = ToExpression[args[[1]]]; nS = ToExpression[args[[2]]]; outFile = args[[3]];
defs = SelectFirst[Import["_build/json/06_robustness.json", "RawJSON"], #[[1]] === "Input" && StringContainsQ[#[[2]], "SCOREBOARD-DEFINITIONS"] &];
ToExpression[defs[[2]]];
colF = scoreColumn[pars, nF]; Print["fast done ", colF["seconds"], " s"];
colS = scoreColumn[slow[4], nS]; Print["slow done ", colS["seconds"], " s"];
fmt[col_] := Table[ToString[NumberForm[100 col["shares"][[j]], {4, 1}]] <> "%", {j, Length[scoreSpec]}];
lines = Join[{"scoreboard, seed 2026, requirement: final-500 mean of a 3000-unit hold > half the draw's own unmanaged mean",
   "fast column: literature parameters, draws made " <> ToString[colF["draws"]] <> ", used " <> ToString[colF["used"]] <> ", excluded (no lions unmanaged) " <> ToString[colF["excluded"]] <>
     ", nominal unmanaged mean lions " <> ToString[colF["nominalMean"]] <> ", seconds " <> ToString[colF["seconds"]],
   "slow column: slow[4], draws made " <> ToString[colS["draws"]] <> ", used " <> ToString[colS["used"]] <> ", excluded (no lions unmanaged) " <> ToString[colS["excluded"]] <>
     ", nominal unmanaged mean lions " <> ToString[colS["nominalMean"]] <> ", seconds " <> ToString[colS["seconds"]],
   "culling: c = 0.5 d1 of the base set (0.2 fast, 0.05 slow), same absolute c for every draw",
   "row | fast | 4x slower"},
  Table[scoreSpec[[j, 1]] <> " | " <> fmt[colF][[j]] <> " | " <> fmt[colS][[j]], {j, Length[scoreSpec]}],
  {"raw shares fast: " <> ToString[colF["shares"], InputForm], "raw shares slow: " <> ToString[colS["shares"], InputForm]}];
Export[outFile, StringRiffle[lines, "\n"], "Text"];
Print[StringRiffle[lines, "\n"]];
