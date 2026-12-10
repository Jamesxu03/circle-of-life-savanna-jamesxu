(* Further checks after review (points 13, 15, 18, 23). Run from the circle-of-life folder:
   wolframscript -file _build/sensitivity2.wl *)
Get["00_common.wl"];
t0 = AbsoluteTime[];
um = unmanaged[pars]; bar = um["mean"]/2; thr = 1.2 0.138;
SeedRandom[2026]; draws = Table[draw[], 200];
ums = unmanaged /@ draws; keep = Flatten@Position[ums, _?(#["pride"] &), {1}, Heads -> False];
(* (A) tighter solver tolerances for the scored hold *)
holdT[u0_, qv_, kap_, T_, tail_, cv_, pp_] := Module[{s},
   s = NDSolveValue[{eqs[qv, kap, 0, cv, pp], Thread[{x[0], y[0], z[0]} == u0]}, {x, y, z}, {t, 0, T}, MaxSteps -> Infinity, PrecisionGoal -> 12, AccuracyGoal -> 14];
   Mean[s[[3]] /@ Subdivide[T - tail, T, 2000]]];
rowsD = {{"baseline", 1, 0, 0}, {"cull c=0.2", 1, 0, 0.2}, {"poach q=0.003", 1, 0.003, 0}};
Do[Print["(A) ", r[[1]], " goals 12/14: ", N@Mean@Boole@Table[holdT[ums[[i]]["state"], r[[3]], r[[2]], 3000, 500, r[[4]], draws[[i]]] > ums[[i]]["mean"]/2, {i, keep}]], {r, rowsD}];
Print["time ", Round[AbsoluteTime[] - t0]];
(* (B) false alarms of the noisy count with no poaching *)
SeedRandom[11];
Module[{s = run[um["state"], 0, 1, 30000], cen, yc, firsts},
  cen = Range[14., 30000., 14.]; yc = s[[2]] /@ cen;
  firsts = Table[Module[{noisy = yc RandomVariate[LogNormalDistribution[0, 0.2], Length[cen]]},
     SelectFirst[Range[9, Length[cen]], Mean[noisy[[# - 8 ;; #]]] > thr &, Missing[]]], {200}];
  Print["(B) mean of the log-normal error factor Exp[0.2^2/2] = ", Round[Exp[0.2^2/2], 0.01]];
  Print["(B) unpoached, noisy yearly count over 30,000 units (", Round[30000 26/365], " yr): trials with any false alarm ", Count[firsts, _Integer], "/200; median years to first false alarm ", If[Count[firsts, _Integer] > 0, Round[Median[Cases[firsts, _Integer]]], "-"]]];
(* (C) sudden poaching: the alarm is the noise-free herd averaged over one lion cycle (131 units) passing thr;
   it is first available at t = 130, when one full cycle of counts exists. The loss time is when the lions
   themselves first fall below the bar. Times are in model units; 26 days per unit converts them to years. *)
cyc[v_] := MovingAverage[v, 131];
lead[u0_, qv_, T_] := Module[{s = run[u0, qv, 1, T], g, ym, zr, iD, tL},
   g = Range[0., T, 1.]; ym = cyc[s[[2]] /@ g]; zr = s[[3]] /@ g;
   iD = SelectFirst[Range[Length[ym]], ym[[#]] > thr &, Missing[]];
   tL = SelectFirst[Range[Length[zr]], zr[[#]] < bar &, Missing[]];
   {If[IntegerQ[iD], g[[iD + 130]], iD], If[IntegerQ[tL], g[[tL]], tL]}];
Print["(C) sudden jump to q=0.007 from today's state: {first alarm t, lions below bar t} ", lead[um["state"], 0.007, 6000]];
Module[{ns = nominalStarts[20], res, lost, kept},
  res = lead[#["state"], 0.006, 6000] & /@ ns;
  lost = Select[res, NumberQ[#[[2]]] &]; kept = Select[res, ! NumberQ[#[[2]]] &];
  Print["(C) q=0.006 from 20 phases {first alarm t, lions below bar t}: ", res];
  Print["(C) phases that lose the pride ", Length[lost], "; years from first alarm to loss: ", N@Round[(#[[2]] - #[[1]]) 26/365, 0.1] & /@ lost];
  Print["(C) phases that keep the pride ", Length[kept], "; of these the alarm fired in ", Count[kept, {_?NumberQ, _}]]];
Print["time ", Round[AbsoluteTime[] - t0]];
(* (D) cycle statistics on the slow reserve (slow[4]) with and without its cull c = 0.05, log variables *)
slowStats[cv_] := Module[{pp = slow[4], sl, ts, xs, ys, zs},
   sl = NDSolveValue[{
      a'[t] == (1 - Exp[a[t]] - a1 Exp[b[t]]/(1 + b1 Exp[a[t]]) /. pp),
      b'[t] == (a1 Exp[a[t]]/(1 + b1 Exp[a[t]]) - a2 Exp[c[t]]/(1 + b2 Exp[b[t]]) - d1 - cv /. pp),
      c'[t] == (a2 Exp[b[t]]/(1 + b2 Exp[b[t]]) - d2 /. pp),
      a[0] == Log[0.8], b[0] == Log[0.15], c[0] == Log[9.]}, {a, b, c}, {t, 0, 60000}, MaxSteps -> Infinity, PrecisionGoal -> 9, AccuracyGoal -> 9];
   ts = Range[15000., 60000., 0.5]; {xs, ys, zs} = Exp[Table[sl[[i]] /@ ts, {i, 3}]];
   {cv, Mean[xs], Min[xs], Mean[ys], Max[ys], Min[ys], Mean[zs]}];
Print["(D) slow[4] {c, mean grass, min grass, mean herd, max herd, min herd, mean lions}: ", slowStats /@ {0., 0.05}];
Print["time ", Round[AbsoluteTime[] - t0]];
(* (E) M3 pool return rho = 1 scored over the same draws, m = 0.1 and 10 *)
Do[Print["(E) M3 rho=1, m=", m, ": share meeting the requirement ",
   N@Mean@Boole@Table[meanZ4[circleEqs[1., m, draws[[i]]], ums[[i]]["state"], 3000, 500, draws[[i]]] > ums[[i]]["mean"]/2, {i, keep}]], {m, {0.1, 10.}}];
Print["total ", Round[AbsoluteTime[] - t0], " s"];
