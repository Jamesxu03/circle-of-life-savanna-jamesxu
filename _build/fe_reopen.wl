(* Notebook skeleton *)
(* fresh kernel, no definitions loaded: open the saved Manipulate notebook and rasterize it *)
dir = FileNameJoin[{Directory[], "_build", "fe_test"}];
Print[UsingFrontEnd[Module[{nb = NotebookOpen[FileNameJoin[{dir, "manip_saved.nb"}]], r}, Pause[20];
    r = Export[FileNameJoin[{dir, "manip_reopened.png"}], Rasterize[nb, ImageResolution -> 90]]; NotebookClose[nb]; r]]];
Print["known symbols in this kernel: run -> ", DownValues[run] =!= {}, "  pars -> ", ValueQ[pars]];
