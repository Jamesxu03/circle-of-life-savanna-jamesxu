(* Notebook skeleton *)
(* evaluate copies of notebooks 03-06 inside a front end; then build notebook 05's Manipulate at three settings,
   export each as a picture and save one into a notebook file for the reopen test.
   Every script symbol lives in the context fe` because the notebooks clear Global`. *)
fe`root = Directory[];
fe`dir = FileNameJoin[{fe`root, "_build", "fe_test"}];
Do[Module[{fe`path = FileNameJoin[{fe`dir, fe`nm <> ".nb"}], fe`t0 = AbsoluteTime[]},
   UsingFrontEnd[Module[{fe`nb = NotebookOpen[fe`path]}, NotebookEvaluate[fe`nb]; NotebookClose[fe`nb]]];
   Print["DONE ", fe`nm, "  ", Round[AbsoluteTime[] - fe`t0], " s  figures now: ", Length[FileNames["*", FileNameJoin[{fe`dir, "figures"}]]]]],
  {fe`nm, {"01_M0_pasture", "02_M1_herd", "03_M2_pride", "04_M3_circle", "06_robustness", "05_interventions"}}];
(* the kernel now holds notebook 05's definitions *)
fe`src = Select[Import[FileNameJoin[{fe`root, "_build", "json", "05_interventions.json"}], "RawJSON"], #[[1]] == "Input" && StringStartsQ[#[[2]], "Manipulate["] &][[1, 2]];
fe`variants = {{"default", fe`src},
   {"q0067", StringReplace[fe`src, "{{qM, 0., \"q\"}" -> "{{qM, 0.0067, \"q\"}"]},
   {"k125_c04", StringReplace[fe`src, {"{{kapM, 1., \"kappa\"}" -> "{{kapM, 1.25, \"kappa\"}", "{{cM, 0., \"c\"}" -> "{{cM, 0.4, \"c\"}"}]}};
Do[Module[{fe`man = ToExpression[fe`v[[2]]]},
   Print["MANIP ", fe`v[[1]], "  head ", Head[fe`man], "  ",
    UsingFrontEnd[Export[FileNameJoin[{fe`dir, "manip_" <> fe`v[[1]] <> ".png"}], fe`man, ImageResolution -> 90]]];
   If[fe`v[[1]] == "q0067", UsingFrontEnd[Module[{fe`nb = CreateDocument[fe`man, Visible -> False]}, Pause[5];
       NotebookSave[fe`nb, FileNameJoin[{fe`dir, "manip_saved.nb"}]]; NotebookClose[fe`nb]]]; Print["saved manip_saved.nb"]]], {fe`v, fe`variants}];
Print["ALL DONE"];
