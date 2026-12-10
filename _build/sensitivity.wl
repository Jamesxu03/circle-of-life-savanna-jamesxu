(* Sensitivity checks added after review (points 8, 15, 23): averaging window, hold length,
   starting phase and transient length for the requirement; lead time of the herd indicator.
   Run from the circle-of-life folder: wolframscript -file _build/sensitivity.wl *)
Get["00_common.wl"];
t0 = AbsoluteTime[];
(* (1) nominal parameters, 20 starting phases on the unmanaged attractor *)
um = unmanaged[pars]; bar = um["mean"]/2; ns = nominalStarts[20];
rowsN = {{"baseline", 1, 0, 0}, {"cull c=0.2", 1, 0, 0.2}, {"poach q=0.003", 1, 0.003, 0}, {"poach q=0.006", 1, 0.006, 0}};
Print["NOMINAL, 20 phases: share passing for hold T and window w"];
Do[Print[r[[1]], ": ", Table[{T, w, Mean@Boole@Table[Last[hold[s["state"], r[[3]], r[[2]], T, w, 0, r[[4]], pars]] > bar, {s, ns}]}, {T, {3000, 6000}}, {w, {300, 500, 1000}}]], {r, rowsN}];
Print["time ", Round[AbsoluteTime[] - t0]];
(* (2) 200 parameter draws: window and transient length *)
SeedRandom[2026]; draws = Table[draw[], 200];
ums = unmanaged /@ draws; keep = Flatten@Position[ums, _?(#["pride"] &), {1}, Heads -> False];
Print["draws with a pride: ", Length[keep], " of 200"];
rowsD = {{"baseline", 1, 0, 0}, {"cull c=0.2", 1, 0, 0.2}, {"poach q=0.003", 1, 0.003, 0}};
Do[Print[r[[1]], " windows 300/500/1000: ", Table[N@Mean@Boole@Table[Last[hold[ums[[i]]["state"], r[[3]], r[[2]], 3000, w, 0, r[[4]], draws[[i]]]] > ums[[i]]["mean"]/2, {i, keep}], {w, {300, 500, 1000}}]], {r, rowsD}];
(* longer transient: carry each unmanaged state a further 18,000 units first *)
umsL = Table[Module[{u = hold[ums[[i]]["state"], 0, 1, 18000, 3000, 0, 0, draws[[i]]]}, <|"state" -> u[[1]], "mean" -> u[[2]]|>], {i, keep}];
Do[Print[r[[1]], " after 18,000 more units of transient, window 500: ", N@Mean@Boole@Table[Last[hold[umsL[[j]]["state"], r[[3]], r[[2]], 3000, 500, 0, r[[4]], draws[[keep[[j]]]]]] > umsL[[j]]["mean"]/2, {j, Length[keep]}]], {r, rowsD}];
Print["time ", Round[AbsoluteTime[] - t0]];
(* (3) herd indicator under slowly rising poaching: q rises linearly to 0.0075 over tRamp, then stays there.
   Cycle means use a moving window of 131 units (one lion cycle) on a grid of 1 unit. *)
SeedRandom[7];
cyc[v_] := MovingAverage[v, 131];
Module[{s0 = run[um["state"], 0, 1, 30000], g, ym},
  g = Range[0., 30000., 1.]; ym = cyc[s0[[2]] /@ g];
  Print["false alarms at q = 0: share of time the cycle-mean herd exceeds 1.2 x 0.138: ", N@Mean@Boole[# > 1.2 0.138 & /@ ym], "; highest cycle mean ", Max[ym]]];
Do[Module[{T = tRamp + 4000., s, g, ym, zm, tLoss, tDet, cen, noisy, dets},
   s = NDSolveValue[{eqs[0.0075 Min[t/tRamp, 1], 1, 0, 0, pars], x[0] == um["state"][[1]], y[0] == um["state"][[2]], z[0] == um["state"][[3]]}, {x, y, z}, {t, 0, T}, MaxSteps -> Infinity, PrecisionGoal -> 9, AccuracyGoal -> 12];
   g = Range[0., T, 1.]; ym = cyc[s[[2]] /@ g]; zm = cyc[s[[3]] /@ g];
   tLoss = SelectFirst[Range[Length[zm]], zm[[#]] < bar &, Missing[]] + 130;
   tDet = SelectFirst[Range[Length[ym]], ym[[#]] > 1.2 0.138 &, Missing[]] + 130;
   cen = Range[14., T, 14.];
   dets = Table[noisy = (s[[2]] /@ cen) RandomVariate[LogNormalDistribution[0, 0.2], Length[cen]];
     SelectFirst[Range[9, Length[cen]], Mean[noisy[[# - 8 ;; #]]] > 1.2 0.138 &, Missing[]], {50}];
   dets = cen[[#]] & /@ DeleteMissing[dets];
   Print["ramp over ", tRamp, " units (", Round[tRamp 26/365], " yr): indicator at t=", tDet, " (q=", 0.0075 Min[tDet/tRamp, 1], "); lions below bar at t=", tLoss, " (q=", 0.0075 Min[tLoss/tRamp, 1], "); lead ", Round[(tLoss - tDet) 26/365], " yr",
    " | noisy census: detected ", Length[dets], "/50, median lead ", Round[(tLoss - Median[dets]) 26/365], " yr, shortest lead ", Round[(tLoss - Max[dets]) 26/365], " yr"]], {tRamp, {1500., 3000., 6000.}}];
Print["total time ", Round[AbsoluteTime[] - t0], " s"];
