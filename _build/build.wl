(* Build the .nb files from _build/json/*.json. Run from the circle-of-life folder: wolframscript -file _build/build.wl *)
files = FileNames["*.json", "_build/json"];
Do[Module[{cells = Import[f, "RawJSON"], nb, out},
   nb = Notebook[Cell[#[[2]], #[[1]]] & /@ cells, StyleDefinitions -> "Default.nb", WindowSize -> {1000, 800}];
   out = FileBaseName[f] <> ".nb";
   Export[out, nb, "NB"]; Print[out, "  ", Length[cells], " cells"]], {f, files}];
