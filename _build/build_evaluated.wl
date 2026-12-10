(* Evaluate one notebook source in a plain kernel and write NN_name.nb WITH its outputs.
   Run from the circle-of-life folder:  wolframscript -file _build/build_evaluated.wl 01_M0_pasture
   Every top-level expression of every Input cell is evaluated in order, as the front end would do it;
   results become Output cells, Print[] becomes Print cells, and any message becomes a Message cell.
   The script's own symbols live in the context ev`, because 00_common.wl clears Global`. *)
ev`name = $ScriptCommandLine[[2]];
ev`cells = Import["_build/json/" <> ev`name <> ".json", "RawJSON"];
ev`line = 0; ev`nOut = 0; ev`nMsg = 0; ev`nb = {}; ev`tAll = AbsoluteTime[];
ev`boxes[r_] := Module[{b = ToBoxes[r, StandardForm]},
   If[! MemberQ[{Graphics, Graphics3D, Legended, Manipulate, Image, GraphicsRow, GraphicsColumn, GraphicsGrid}, Head[r]] && ByteCount[b] > 400000,
    b = ToBoxes[Short[r, 12], StandardForm]]; b];
Do[
  If[ev`c[[1]] =!= "Input",
   AppendTo[ev`nb, Cell[ev`c[[2]], ev`c[[1]]]],
   ev`held = ImportString[ev`c[[2]], {"Package", "HeldExpressions"}];
   ev`first = ev`line + 1; ev`after = {}; ev`t0 = AbsoluteTime[];
   Do[ev`line++; ev`printed = {};
    Block[{$MessageList = {}, Print = (AppendTo[ev`printed, {##}] &)},
     ev`r = ReleaseHold[ev`h]; ev`msgs = $MessageList];
    Scan[AppendTo[ev`after, Cell[BoxData[ToBoxes[Row[#], StandardForm]], "Print"]] &, ev`printed];
    If[ev`msgs =!= {}, ev`nMsg += Length[ev`msgs];
     AppendTo[ev`after, Cell[ToString[ev`msgs], "Message"]]];
    If[ev`r =!= Null, ev`nOut++;
     AppendTo[ev`after, Cell[BoxData[ev`boxes[ev`r]], "Output", CellLabel -> "Out[" <> ToString[ev`line] <> "]="]]],
    {ev`h, ev`held}];
   AppendTo[ev`nb, Cell[ev`c[[2]], "Input", CellLabel -> "In[" <> ToString[ev`first] <> "]:="]];
   ev`nb = Join[ev`nb, ev`after];
   WriteString["stdout", "[In ", ev`first, "] ", Round[AbsoluteTime[] - ev`t0, 0.01], " s  outputs so far ", ev`nOut,
    If[ev`msgs =!= {}, "   MESSAGES: " <> ToString[ev`msgs], ""], "\n"]],
  {ev`c, ev`cells}];
ev`file = ev`name <> ".nb";
Export[ev`file, Notebook[ev`nb, StyleDefinitions -> "Default.nb", WindowSize -> {1000, 800}], "NB"];
WriteString["stdout", ev`file, "  cells ", Length[ev`nb], "  outputs ", ev`nOut, "  messages ", ev`nMsg, "  bytes ", FileByteCount[ev`file],
  "  total ", Round[AbsoluteTime[] - ev`tAll, 0.1], " s\n"];
