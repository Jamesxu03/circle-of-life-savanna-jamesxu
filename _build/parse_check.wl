(* Notebook skeleton *)
(* light check: each built notebook parses as a Notebook expression and has the expected cell styles *)
Do[Module[{nb = Get[f], cells},
   cells = Cases[nb, Cell[_, st_String, ___] :> st, {2}];
   Print[f, "  head ", Head[nb], "  cells ", Length[cells], "  ", Tally[cells]]], {f, FileNames["0*.nb"]}];
