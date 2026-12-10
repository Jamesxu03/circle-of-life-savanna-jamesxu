(* Regression checks: recompute the report's key numbers from 00_common.wl and compare them
   with the values quoted in the report, each within a stated tolerance.
   Run from the circle-of-life folder:  wolframscript -file _build/check_numbers.wl
   Prints PASS or FAIL for each check and exits with status 1 if any check fails.
   The checker's own symbols live in the context chk`, because 00_common.wl clears Global`. *)
Get["00_common.wl"];
chk`fails = 0;
chk`check[name_String, value_?NumericQ, target_?NumericQ, tol_?NumericQ] := Module[{ok = Abs[value - target] <= tol},
   If[! ok, chk`fails++];
   Print[If[ok, "PASS  ", "FAIL  "], name, ":  computed ", ToString[NumberForm[N[value], 6]], ", report ", target, " +/- ", tol]];
chk`checkTrue[name_String, test_] := (If[! TrueQ[test], chk`fails++]; Print[If[TrueQ[test], "PASS  ", "FAIL  "], name]);
(* bisection for a sign change of f between lo and hi *)
chk`root[f_, lo0_, hi0_, n_: 30] := Module[{lo = lo0, hi = hi0, mid, slo = Sign[f[lo0]]},
   Do[mid = (lo + hi)/2; If[Sign[f[mid]] == slo, lo = mid, hi = mid], {n}]; (lo + hi)/2];

(* analytic thresholds *)
chk`check["fold of M0, Y_SN at kappa = 1", YSN[1] /. pars, 0.267, 0.0005];
chk`check["Hopf of M1, kappa_H", kapH /. pars, 0.544, 0.0005];
chk`check["poaching fold q_SN at kappa = 1", qSN[1] /. pars, 0.0074, 0.00005];
chk`check["lion death rate at the fold, d2 + q_SN (Kuznetsov and Rinaldi)", (d2 + qSN[1]) /. pars, 0.01739, 0.000005];
chk`check["herd equilibrium y* unpoached", fp3[1., 0.][[2]], 0.125, 0.0005];
chk`check["herd equilibrium y* at q = q_H", fp3[1., 0.0066][[2]], 0.249, 0.002];
chk`check["cull that removes the lions, c_max", With[{xx = fp3[1., 0.][[1]]}, (f1[xx] - d1) /. pars], 0.785, 0.0005];

(* stability boundaries of the coexistence point, from the eigenvalues *)
chk`check["3D Hopf in kappa at q = 0", chk`root[maxRe[#, 0.] &, 0.6, 0.9], 0.768, 0.001];
chk`check["upper Hopf in q, q_H", chk`root[maxRe[1., #] &, 0.005, 0.0072], 0.0066, 0.00005];
chk`check["lower Hopf in q", chk`root[maxRe[1., #] &, 0.002, 0.005], 0.0033, 0.00005];

(* simulated quantities *)
chk`check["re-invasion threshold q_inv", qInv[pars], 0.00135, 0.00002];
chk`um = unmanaged[pars];
chk`check["unmanaged mean lions (the bar is half of it)", chk`um["mean"], 9.06, 0.02];

(* the cull on the attractor: each run must reach its end time before it is averaged *)
chk`cull = Table[Module[{s = run[{0.8, 0.15, 9.}, 0, 1, 60000, cv, pars], ts = Range[15000., 60000., 0.25], xs, ys, zs},
    chk`checkTrue["run with c = " <> ToString[cv] <> " reached t = 60000", s[[1]]["Domain"][[1, 2]] >= 60000];
    {xs, ys, zs} = Table[s[[i]][ts], {i, 3}];
    <|"mx" -> Mean[xs], "nx" -> Min[xs], "my" -> Mean[ys], "xy" -> Max[ys], "mz" -> Mean[zs]|>], {cv, {0., 0.2}}];
chk`check["mean grass, no cull", chk`cull[[1, "mx"]], 0.745, 0.002];
chk`check["mean grass, c = 0.2", chk`cull[[2, "mx"]], 0.797, 0.002];
chk`check["lowest grass, no cull", chk`cull[[1, "nx"]], 0.151, 0.002];
chk`check["lowest grass, c = 0.2", chk`cull[[2, "nx"]], 0.555, 0.002];
chk`check["highest herd, c = 0.2 (below the fold 0.267)", chk`cull[[2, "xy"]], 0.247, 0.002];
chk`check["mean lions, c = 0.2", chk`cull[[2, "mz"]], 7.13, 0.02];
chk`checkTrue["the cull keeps the herd below the fold", chk`cull[[2, "xy"]] < (YSN[1] /. pars)];

Print[If[chk`fails == 0, "ALL CHECKS PASSED", ToString[chk`fails] <> " CHECK(S) FAILED"]];
Exit[If[chk`fails == 0, 0, 1]];
