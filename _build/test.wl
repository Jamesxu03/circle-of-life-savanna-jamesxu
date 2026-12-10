(* Evaluate every Input cell of one notebook source in order, in a plain kernel.
   Run from the circle-of-life folder: wolframscript -file _build/test.wl 01_M0_pasture
   The tester's own symbols live in the context tst`, because 00_common.wl clears Global`. *)
tst`name = $ScriptCommandLine[[2]];
tst`cells = Import["_build/json/" <> tst`name <> ".json", "RawJSON"];
If[! DirectoryQ["_build/test_out"], CreateDirectory["_build/test_out"]];
tst`k = 0; tst`tAll = AbsoluteTime[];
Do[If[tst`c[[1]] === "Input", tst`k++;
   tst`t0 = AbsoluteTime[];
   Block[{$MessageList = {}}, tst`r = ToExpression[tst`c[[2]]]; tst`msgs = $MessageList];
   Print["[", tst`k, "] ", Round[AbsoluteTime[] - tst`t0, 0.01], " s  head ", Head[tst`r], If[tst`msgs =!= {}, "   MESSAGES: " <> ToString[tst`msgs], ""],
    If[MemberQ[{Graphics, Graphics3D, Legended, Manipulate, Symbol, Function, Null, Notebook, InterpolatingFunction}, Head[tst`r]] || ByteCount[tst`r] > 6000, "",
     "   = " <> StringTake[ToString[tst`r, InputForm], UpTo[500]]]];
   If[MemberQ[{Graphics, Graphics3D, Legended}, Head[tst`r]],
    Export["_build/test_out/" <> tst`name <> "_" <> IntegerString[tst`k, 10, 2] <> ".png", tst`r, ImageResolution -> 70]]], {tst`c, tst`cells}];
Print["total ", Round[AbsoluteTime[] - tst`tAll, 0.1], " s"];
