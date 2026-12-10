(* ::Package:: *)
(* 00_common.wl - shared definitions for every notebook in this folder.
   Load it first in each notebook:  SetDirectory[NotebookDirectory[]]; Get["00_common.wl"];
   Loading it clears every Global` symbol, so load it at the top, in a fresh kernel.
   Plain ASCII on purpose: kap = kappa (relative carrying capacity), rho = nutrient-return strength,
   q = extra lion mortality (poaching), c = culling of grazers, imm = lion immigration.
   Started from notes/starter_definitions_kappa.wl (tested in Wolfram 15.0.1); the block at the end
   ("additions for the notebooks") was added and tested on 6 Dec 2026. *)

ClearAll["Global`*"];
pars = {a1 -> 5., b1 -> 3., a2 -> 0.1, b2 -> 2., d1 -> 0.4, d2 -> 0.01};
with[pp_, new_] := Normal@Join[Association[pp], Association[new]];   (* override parameters *)

f1[x_] := a1 x/(1 + b1 x);
f2[y_] := a2 y/(1 + b2 y);

(* right-hand side in plain symbols x, y, z.
   q = extra lion mortality, kap = relative carrying capacity (may be an expression),
   imm = lion immigration, c = culling of grazers. All four arguments are required. *)
chain[q_, kap_, imm_, c_] := {
   x (1 - x/kap) - f1[x] y,
   f1[x] y - f2[y] z - (d1 + c) y,
   f2[y] z - (d2 + q) z + imm};
toT = {x -> x[t], y -> y[t], z -> z[t]};

(* ---------- M0: pasture under a fixed herd Y ---------- *)
m0[kap_] := x (1 - x/kap) - f1[x] Y;
YT = 1/a1;                                              (* transcritical: 0.200 *)
YSN[kap_] := (1 + kap b1)^2/(4 a1 b1 kap);              (* fold: 0.267 at kap = 1 *)
xSN[kap_] := (kap b1 - 1)/(2 b1);                       (* fold location: 0.333 at kap = 1 *)
(* check: Solve[m0[k] == 0, x] // FullSimplify ; YSN[1] /. pars *)

(* ---------- M1: grass and grazers ---------- *)
xs = d1/(a1 - b1 d1);                                   (* grazer nullcline: 0.105 *)
rm2[kap_] := {x (1 - x/kap) - f1[x] y, y (f1[x] - d1)};
jac2[kap_] := D[rm2[kap], {{x, y}}];
trace2[kap_] := FullSimplify[Tr[jac2[kap]] /. y -> (1 - x/kap) (1 + b1 x)/a1 /. x -> xs];
kapH = 1/b1 + 2 xs;                                     (* Hopf: 0.544 at baseline *)
(* check: Solve[trace2[k] == 0, k] should return kapH ; kapH /. pars *)

(* ---------- M2: coexistence point, eigenvalues, thresholds ---------- *)
(* full form: every argument explicit, so a parameter list can never be mistaken for a culling rate *)
fp3[kap_?NumericQ, qv_?NumericQ, cv_?NumericQ, pp_List] := Module[{ys, sol, xsol, zs},
   ys = (d2 + qv)/(a2 - b2 (d2 + qv)) /. pp;
   If[! TrueQ[0 < ys < Infinity], Return[Missing["NoHerdEquilibrium"]]];
   sol = NSolve[((1 - x/kap) (1 + b1 x) == a1 ys) /. pp, x, Reals];
   If[sol === {}, Return[Missing["PastFold"]]];
   xsol = Max[x /. sol];
   zs = (f1[xsol] - d1 - cv) (1 + b2 ys)/a2 /. pp;
   If[zs > 0, {xsol, ys, zs}, Missing["NoLions"]]];
fp3[kap_?NumericQ, qv_?NumericQ] := fp3[kap, qv, 0, pars];          (* short form: baseline, no culling *)

(* symbolic Jacobian; kk, qq, cc are placeholders and must never be given values *)
jac3 = D[chain[qq, kk, 0, cc], {{x, y, z}}];
eig3[kap_?NumericQ, qv_?NumericQ, cv_?NumericQ, pp_List] := With[{fp = fp3[kap, qv, cv, pp]},
   If[MissingQ[fp], Missing["NoPoint"],
    Eigenvalues[jac3 /. {kk -> kap, qq -> qv, cc -> cv} /. pp /. Thread[{x, y, z} -> fp]]]];
(* largest real part; returns +1 where no coexistence point exists, so root-finders stay inside the valid range *)
maxRe[kap_?NumericQ, qv_?NumericQ, cv_?NumericQ, pp_List] := With[{e = eig3[kap, qv, cv, pp]},
   If[MissingQ[e], 1., Max[Re[e]]]];
maxRe[kap_?NumericQ, qv_?NumericQ] := maxRe[kap, qv, 0, pars];

(* Plot first, then bracket. Expected roots:
   3D Hopf in kap at q = 0: 0.768
     kapH3 = k /. FindRoot[maxRe[k, 0], {k, 0.75, 0.80}]
   poaching at kap = 1: 0.00330 (coexistence point becomes stable) and 0.00660 (lions lost)
     qH1 = v /. FindRoot[maxRe[1., v], {v, 0.0030, 0.0035}]
     qH2 = v /. FindRoot[maxRe[1., v], {v, 0.0064, 0.0068}] *)
qSN[kap_] := a2 YSN[kap]/(1 + b2 YSN[kap]) - d2;        (* fold: 0.00739 at kap = 1 *)
(* culling: z* reaches zero at c = f1[x*] - d1 = 0.785 ; coexistence point stable from c = 0.34 *)

(* ---------- integration helpers ---------- *)
eqs[qv_, kap_, imm_, cv_, pp_List] :=
  Thread[{x'[t], y'[t], z'[t]} == (chain[qv, kap, imm, cv] /. pp /. toT)];

(* hold the parameters for time T from state u0; return {end state, mean z over the last `tail`}.
   If populations get very small (anything near a threshold, or the slow-grazer runs), integrate
   Log[x], Log[y], Log[z] instead: AccuracyGoal means nothing for values like 10^-40. *)
hold[u0_, qv_, kap_, T_, tail_, imm_, cv_, pp_List] := Module[{s},
   s = NDSolveValue[{eqs[qv, kap, imm, cv, pp], Thread[{x[0], y[0], z[0]} == u0]},
     {x, y, z}, {t, 0, T}, MaxSteps -> Infinity, PrecisionGoal -> 9, AccuracyGoal -> 12];
   {Through[s[T]], Mean[s[[3]] /@ Subdivide[T - tail, T, 2000]]}];

(* sweep a list of kap values, carrying the end state; returns {kap, mean z} pairs.
   Up: sweepKap[Range[0.3, 1.5, 0.02], {0.3, 0.12, 2.}, 30000, 10000, 0, pars]
   Down: start from the last state of the up sweep, with a small imm (say 10^-9) so lions can return;
   say so in the caption. Near kap = 1.35 lions decay with an e-folding time of about 10,000 (about 40,000 at 1.33), so
   30,000 is too short there: lengthen the run and check the slope of Log[z]. *)
sweepKap[kaps_, u0_, T_, tail_, imm_, pp_List] := Module[{u = u0, zm, out = {}},
   Do[{u, zm} = hold[u, 0, k, T, tail, imm, 0, pp]; AppendTo[out, {k, zm}], {k, kaps}];
   out];
(* grazers N times slower: slow[N_] := with[pars, {a1 -> 5./N, d1 -> 0.4/N}];  sweepKap[..., slow[2]] *)

(* ---------- the requirement ---------- *)
(* 1. the unmanaged reserve for one parameter set: start near that set's coexistence point
      (1% off) when it exists, burn in, then measure two successive windows.
      Returns <|"state", "mean", "pride"|>; "pride" is False when lions are absent or still decaying. *)
unmanaged[pp_List] := Module[{fp = fp3[1., 0., 0., pp], u0, u1, u2, z1, z2},
   u0 = If[MissingQ[fp], {0.8, 0.15, 9.}, fp {1.01, 1.01, 0.99}];
   {u1, z1} = hold[u0, 0, 1, 9000, 3000, 0, 0, pp];
   {u2, z2} = hold[u1, 0, 1, 3000, 3000, 0, 0, pp];
   <|"state" -> u2, "mean" -> z2, "pride" -> (z2 > 0.05 && z2 > 0.5 z1)|>];

(* 2. does an intervention (kap, q, c) meet the requirement, starting from a given unmanaged record? *)
meetsFrom[um_Association, kap_, qv_, cv_, pp_List] :=
  Last[hold[um["state"], qv, kap, 3000, 500, 0, cv, pp]] > um["mean"]/2;

(* 3. parameter draws: make them ONCE, reuse the same draws for every scoreboard row and every F8 cell *)
SeedRandom[2026];
draw[] := Thread[Keys[pars] -> (Values[pars] RandomReal[{0.8, 1.2}, Length[pars]])];
(* draws = Table[draw[], 200];
   ums   = unmanaged /@ draws;                              (* the slow part: do it once and save it *)
   keep  = Flatten@Position[ums, _?(#["pride"] &), {1}, Heads -> False];   (* draws with a pride *)
   share[kap_, qv_, cv_] := Mean@Boole@Table[meetsFrom[ums[[i]], kap, qv, cv, draws[[i]]], {i, keep}];
   share[1.15, 0, 0]                                        (* Python, 6000 draws: 0.736; Wolfram 15.0.1, 2000 draws: 0.738; 150-200 draws scatter by +-0.03 *) *)

(* 4. several starts on the nominal unmanaged attractor (different phases), for the nominal column *)
nominalStarts[n_] := Module[{um = unmanaged[pars], u, zm},
   u = um["state"];
   Table[{u, zm} = hold[u, 0, 1, 137., 137., 0, 0, pars];
    <|"state" -> u, "mean" -> um["mean"], "pride" -> True|>, {n}]];

(* ---------- M3: closing the circle ---------- *)
(* nutrient pool n with turnover m raises capacity; rho = 0 recovers M2 *)
circleEqs[rho_, m_, pp_List] := Join[
   Thread[{x'[t], y'[t], z'[t]} == (chain[0, 1 + rho n[t], 0, 0] /. pp /. toT)],
   {n'[t] == (m (d1 y[t] + d2 z[t] - n[t]) /. pp)}];
(* instantaneous limit: capacity follows the death flux directly *)
circleInstantEqs[rho_, pp_List] :=
  Thread[{x'[t], y'[t], z'[t]} == (chain[0, 1 + rho (d1 y + d2 z), 0, 0] /. pp /. toT)];
(* growth-rate variant, for comparison: nutrients speed regrowth instead of raising capacity *)
circleRateEqs[rho_, pp_List] :=
  Thread[{x'[t], y'[t], z'[t]} ==
    ({(1 + rho (d1 y + d2 z)) x (1 - x) - f1[x] y, f1[x] y - f2[y] z - d1 y, f2[y] z - d2 z} /. pp /. toT)];

(* mean lions over the last `tail` of a run of length T, for the three-state variants ... *)
meanZ3[eq_, u0_, T_, tail_] := Module[{s},
   s = NDSolveValue[{eq, Thread[{x[0], y[0], z[0]} == u0]}, z, {t, 0, T}, MaxSteps -> Infinity];
   Mean[s /@ Subdivide[T - tail, T, 2000]]];
(* ... and for the pool variant, which has a fourth state; start the pool at the current death flux *)
meanZ4[eq_, u0_, T_, tail_, pp_List] := Module[{s, n0},
   n0 = (d1 u0[[2]] + d2 u0[[3]]) /. pp;
   s = NDSolveValue[{eq, Thread[{x[0], y[0], z[0]} == u0], n[0] == n0}, z, {t, 0, T}, MaxSteps -> Infinity];
   Mean[s /@ Subdivide[T - tail, T, 2000]]];
(* meanZ3[circleInstantEqs[1., pars], {0.8, 0.15, 9.}, 20000, 5000]        expect 3.52
   meanZ4[circleEqs[1., 0.1, pars], {0.8, 0.15, 9.}, 20000, 5000, pars]    expect about 9.0
   meanZ3[circleRateEqs[1., pars], {0.8, 0.15, 9.}, 20000, 5000]           expect about 8.7 *)

(* ---------- tested extras ---------- *)
(* re-invasion threshold q_inv: mean of f2[y] over 10 whole lion-free cycles, minus d2.
   Tested: period 19.80, q_inv = 0.001352 *)
qInv[pp_List] := Module[{sol, ev, times, t1, t2},
   {sol, ev} = Reap[NDSolveValue[{Thread[{x'[t], y'[t]} == (rm2[1] /. pp /. {x -> x[t], y -> y[t]})],
       x[0] == 0.5, y[0] == 0.2, WhenEvent[x[t] > 0.5, Sow[t]]}, {x, y}, {t, 0, 3000},
      MaxSteps -> Infinity, PrecisionGoal -> 10, AccuracyGoal -> 12]];
   times = ev[[1]]; t1 = times[[-11]]; t2 = times[[-1]];
   NIntegrate[f2[sol[[2]][t]] /. pp, {t, t1, t2}, MaxRecursion -> 20, AccuracyGoal -> 8]/(t2 - t1) - (d2 /. pp)];

(* largest Lyapunov exponent from the variational equation.
   Tested: lyapVar[chain[0, 1, 0, 0], {x, y, z}, pars, {0.8, 0.2, 8.}] = 0.0065 (13 s);
           with kap = 0.9 (a cycle) it gives 0.00007, i.e. zero *)
lyapVar[rhs_, vars_, pp_, u0_, tau_: 5., n_: 4000, tTrans_: 5000., goals_: {10, 12}] :=
  Module[{F = rhs /. pp, J = D[rhs, {vars}] /. pp, m = Length[vars], vt, wt, w, sub, eq, a, v, sol, sum = 0.},
   vt = Through[vars[t]]; wt = Array[w[#][t] &, m]; sub = Thread[vars -> vt];
   eq = Join[Thread[D[vt, t] == (F /. sub)], Thread[D[wt, t] == ((J /. sub) . wt)]];
   a = NDSolveValue[{Thread[D[vt, t] == (F /. sub)], Thread[(vt /. t -> 0) == u0]},
     vt /. t -> tTrans, {t, 0, tTrans}, MaxSteps -> Infinity, Sequence @@ If[goals === {10, 12}, {}, {PrecisionGoal -> goals[[1]], AccuracyGoal -> goals[[2]]}]];
   v = Normalize[RandomReal[{-1, 1}, m]];
   Do[sol = NDSolveValue[{eq, Thread[(vt /. t -> 0) == a], Thread[(wt /. t -> 0) == v]},
      Join[vt, wt] /. t -> tau, {t, 0, tau}, PrecisionGoal -> goals[[1]], AccuracyGoal -> goals[[2]]];
    a = sol[[;; m]]; v = sol[[m + 1 ;;]]; sum += Log[Norm[v]]; v = Normalize[v], {n}];
   sum/(n tau)];

(* M0 hysteresis run with a seed of 10^-6 so grass can return: herd 0.15, then 0.30, then hend.
   Tested: m0run[0.19] /@ {49, 99, 400} = {0.774, 2.0*10^-6, 0.691}  (recovers below YT = 0.2)
           m0run[0.21] /@ {49, 99, 400} = {0.774, 2.0*10^-6, 2.0*10^-5}  (no recovery) *)
herd[t_] := Piecewise[{{0.15, t < 50}, {0.30, t < 100}}, hend];
m0run[he_] := Block[{hend = he}, NDSolveValue[{x'[t] == x[t] (1 - x[t]) - (f1[x[t]] /. pars) herd[t] + 10^-6,
     x[0] == 0.8}, x, {t, 0, 400}]];


(* ====================== additions for the notebooks ====================== *)

(* grazers n times slower (a1 and d1 divided by n): the calibration dial of notebook 06 *)
slow[n_] := with[pars, {a1 -> 5./n, d1 -> 0.4/n}];

(* hold in log variables: use it wherever a population gets very small (near thresholds, slow grazers,
   lion-free states). Returns {end state {x,y,z}, mean z over the tail, min z, max z, slope of ln z over the tail}.
   Extra options go to NDSolveValue, e.g. Method -> "StiffnessSwitching" for the sourced clocks. *)
holdL[u0_, qv_, kap_, T_, tail_, pp_List, opts___] := Module[{s, a, b, c, m, ts, zs},
   s = NDSolveValue[{
      a'[t] == (1 - Exp[a[t]]/kap - a1 Exp[b[t]]/(1 + b1 Exp[a[t]]) /. pp),
      b'[t] == (a1 Exp[a[t]]/(1 + b1 Exp[a[t]]) - a2 Exp[c[t]]/(1 + b2 Exp[b[t]]) - d1 /. pp),
      c'[t] == (a2 Exp[b[t]]/(1 + b2 Exp[b[t]]) - d2 - qv /. pp),
      m'[t] == Exp[c[t]],
      a[0] == Log[u0[[1]]], b[0] == Log[u0[[2]]], c[0] == Log[u0[[3]]], m[0] == 0},
     {a, b, c, m}, {t, 0, T}, opts, MaxSteps -> Infinity, PrecisionGoal -> 9, AccuracyGoal -> 9];
   ts = Subdivide[T - tail, T, 20000]; zs = s[[3]] /@ ts;
   {Exp[{s[[1]][T], s[[2]][T], s[[3]][T]}], (s[[4]][T] - s[[4]][T - tail])/tail, Exp[Min[zs]], Exp[Max[zs]],
    (s[[3]][T] - s[[3]][T - tail])/tail}];
(* between sweep steps: a small relative nudge (never an additive one: the herd can be below 10^-4),
   and a floor on lions so that they can return on the way down *)
kick[u_] := u Exp[1.*^-4 {1, -1, 1}];
floor6[u_] := {u[[1]], u[[2]], Max[u[[3]], 1.*^-6]};

(* mean of f2[y] over whole cycles of the lion-free system at carrying capacity kap and culling cv.
   The lions' invasion rate is f2bar[kap, cv, pp] - (d2 + q).  Tested: 0.011352 at kap = 1 (so q_inv = 0.001352);
   the rate changes sign at kap = 1.3231 (c = 0) and 2.2889 (c = 0.4). *)
f2bar[kap_?NumericQ, cv_?NumericQ, pp_List : pars, g_ : 10] := Module[{sol, ev, times, t1, t2, a, b},
   {sol, ev} = Reap[NDSolveValue[{a'[t] == (1 - Exp[a[t]]/kap - a1 Exp[b[t]]/(1 + b1 Exp[a[t]]) /. pp),
       b'[t] == (a1 Exp[a[t]]/(1 + b1 Exp[a[t]]) - d1 - cv /. pp), a[0] == Log[0.5], b[0] == Log[0.2],
       WhenEvent[a[t] > Log[0.5], Sow[t]]}, {a, b}, {t, 0, 6000}, MaxSteps -> Infinity, PrecisionGoal -> g, AccuracyGoal -> g]];
   If[ev === {} || Length[ev[[1]]] < 12, Return[f2[Exp[sol[[2]][6000]]] /. pp]];     (* no cycle: steady state *)
   times = ev[[1]]; t1 = times[[-11]]; t2 = times[[-1]];
   NIntegrate[f2[Exp[sol[[2]][t]]] /. pp, {t, t1, t2}, MaxRecursion -> 20, AccuracyGoal -> 9]/(t2 - t1)];

(* a full solution object for plotting: {x, y, z} as functions of t *)
run[u0_, qv_, kap_, T_, cv_ : 0, pp_List : pars] := NDSolveValue[{eqs[qv, kap, 0, cv, pp], Thread[{x[0], y[0], z[0]} == u0]},
   {x, y, z}, {t, 0, T}, MaxSteps -> Infinity, PrecisionGoal -> 9, AccuracyGoal -> 12];

(* one look for every figure, and one place to export from *)
figStyle = {Frame -> True, BaseStyle -> {FontFamily -> "Helvetica", FontSize -> 12}, ImageSize -> 420};
saveFig[name_String, g_] := (If[! DirectoryQ["figures"], CreateDirectory["figures"]];
   Export[FileNameJoin[{"figures", name <> ".png"}], g, ImageResolution -> 200]);
