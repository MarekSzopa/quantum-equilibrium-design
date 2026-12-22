(* Run in a fresh kernel. Figure 1 clears the Global context. *)
SetDirectory[DirectoryName[ExpandFileName[$InputFileName]]];
UsingFrontEnd[
 Print[$Version];
 With[{boxes=First@Cases[Get["Figure1_parameter_regions.nb"],Cell[BoxData[b_],"Input",___]:>b,Infinity]},
   ToExpression[boxes,StandardForm]];
 If[Head[fig]=!=Graphics3D || !TrueQ[FullSimplify[2 f2a[t]^2-(1+t)f2a[t]-(1-t)^2==0]] ||
     Abs[f2a[1/5]-0.9403124237432849]>10^-12,Print["Check Figure 1"];Exit[1]];
 out=FileNameJoin[{ParentDirectory[Directory[]],"rendered"}];
 If[FileExistsQ[out],Print["Choose a clean copy or move the existing rendered directory."];Exit[1]];
 CreateDirectory[out];
 render[name_,g_]:=Module[{path=FileNameJoin[{out,"Figure"<>name<>".png"}]},
    If[!MemberQ[{Graphics,Graphics3D},Head[g]]||Export[path,g,"PNG",ImageResolution->144]===$Failed,
      Print["Export failed for Figure ",name];Exit[1]];
    Print[path]];
 render["1",fig];
 (* Replace the front end's notebook path by this script's directory. *)
 run[file_]:=Module[{cells},
   cells=Cases[Get[file],Cell[BoxData[b_],"Input",opt___]/;FreeQ[{opt},Evaluatable->False]:>b,Infinity];
   Do[ToExpression[box/.RowBox[{"NotebookDirectory","[","]"}]->RowBox[{"Directory","[","]"}],StandardForm],{box,cells}]];
 run["Figure2&3_payoff_regions.nb"];
 render["2",fig2];render["3",fig3];
 run["Figure4_hardware_results.nb"];
 If[Dimensions[points4]=!={3,100,2},Print["Incomplete data"];Exit[1]];
 render["4",fig4];
 Export[FileNameJoin[{out,"payoff_pairs.csv"}],N[Flatten[points4,1]],"CSV"];
 Print["Finished. Mean payoffs by panel: ",N[Mean/@points4]];
];