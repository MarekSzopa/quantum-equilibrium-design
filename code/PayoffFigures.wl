(* The row and column payoffs are always the first and second coordinates. *)
BeginPackage["PayoffFigures`"];
Figure2::usage="Figure2[] draws all six examples.";
Figure4::usage="Figure4[] draws the three hardware examples.";
PayoffPoints::usage="PayoffPoints[] returns a 3 by 100 array of ordered payoff pairs.";
Begin["`Private`"];
raw=FileNameJoin[{DirectoryName[$InputFileName],"..","data","raw"}];
(* Game label, s1, s2, s4, alpha. In all games s3=1. *)
games2={{"1a (BoS)",1/3,7/10,0,Pi/4},{"2a (Chicken)",7/10,1/2,0,Pi/4},
 {"3a (PD)",4/5,0,2/5,Pi/2},{"1b (BoS)",0,1/2,1/3,Pi/4},
 {"2b (RCG)",0,1/3,1/2,Pi/4},{"3b (Deadlock)",1/6,0,1/3,Pi/4}};
games4={{"1a (BoS)",1/4,3/5,0,Pi/4},{"3a (PD)",3/4,0,1/5,Pi/4},
 {"3a (PD)",7/8,0,3/8,Pi/2}};
pairs[{_,a_,b_,d_,_}]:={{a,a},{b,1},{1,b},{d,d}};
readRuns[suffix_,shots_]:=Module[{lines,parse,rows},
 lines=Import[FileNameJoin[{raw,"wyniki_"<>suffix<>".txt"}],"Lines"];
 parse[line_]:=Module[{rules},
   rules=StringCases[line,"'"~~k:("00"|"01"|"10"|"11")~~"'"~~WhitespaceCharacter...~~":"~~WhitespaceCharacter...~~n:DigitCharacter.. :> (k -> FromDigits[n])];
   Lookup[Association[rules],{"00","01","10","11"},0]];
 rows=parse /@ lines;
 If[Dimensions[rows]=!={100,4}||!AllTrue[rows,Total[#]==shots&],
    Print["Check raw counts for ",suffix];Return[$Failed]];
 rows/shots];
PayoffPoints[]:=Module[{pure,comp},
 pure=readRuns["czysta",1024];
 comp=readRuns[#,256]& /@ {"IIa","IiZa","iZIa","iZiZa"};
 If[!FreeQ[{pure,comp},$Failed],Return[$Failed]];
 MapThread[Dot,{{pure,pure,Mean[comp]},pairs /@ games4}]];

(* Intersect the simplex with both players' obedience inequalities.
   Project the vertices to payoff space and take their convex hull. *)
ceRegion[game_]:=Module[{a,b,d,g,v,p,ord,half,hull},
 {a,b,d}=game[[2;;4]];
 g=Join[IdentityMatrix[4],{{a-1,b-d,0,0},{0,0,1-a,d-b},{a-1,0,b-d,0},{0,1-a,0,d-b}}];
 v=Prepend[#,{1,1,1,1}]& /@ Subsets[g,{3}];
 p=LinearSolve[#,{1,0,0,0}]& /@ Select[v,Det[#]!=0&];
 ord=SortBy[Union[(#.pairs[game])& /@ Select[p,Min[g.#]>=0&]],N];
 If[Length[ord]<3,Return[{}]];
 half[pts_]:=Module[{h={}},Do[
    While[Length[h]>1&&Det[{h[[-1]]-h[[-2]],pt-h[[-1]]}]<=0,h=Most[h]];
    AppendTo[h,pt],{pt,pts}];Most[h]];
 hull=Join[half[ord],half[Reverse[ord]]];
 {EdgeForm[Directive[Darker[Yellow],AbsoluteThickness[.65]]],FaceForm[Directive[Yellow,Opacity[.35]]],Polygon[hull]}];

ring[xy_]:={Red,AbsoluteThickness[1.65],Circle[xy,.0145]};
tag[xy_,name_,color_,offset_]:=Text[Style[Subscript["NE",name],14,color,FontFamily->"Helvetica"],Offset[offset,xy]];
cloud[pts_,size_]:={RGBColor[0,.65,.65],Opacity[.52],PointSize[size],Point[pts]};
zoom[pts_,q_,idx_]:=Module[{factor,h,lo,hi,centre,bl,tr,move,sides},
 {factor,h,bl}={{5,{.050,.034},{.065,.585}},{5,{.055,.048},{.115,.558}},{9,{.025,.019},{.070,.685}}}[[idx]];
 centre=Mean[{q,Mean[pts]}];lo=centre-h;hi=centre+h;
 tr=bl+2 factor h;
 move[x_]:=bl+factor (x-lo);
 sides=If[idx===1,{{tr,hi},{{tr[[1]],bl[[2]]},{hi[[1]],lo[[2]]}}},
   {{bl,lo},{tr,hi}}];
 If[!AllTrue[pts,And@@MapThread[Less,{lo,#,hi}]&],Print["Inset bounds exceeded in panel ",idx]];
 {{Dashed,GrayLevel[.25],AbsoluteThickness[.85],Line/@sides,
     EdgeForm[Directive[GrayLevel[.25],Dashed,AbsoluteThickness[.9]]],FaceForm[None],Rectangle[lo,hi],
     FaceForm[If[idx==1,White,RGBColor[.94,.97,.99]]],Rectangle[bl,tr]},
   cloud[move /@ pts,.018],ring[move[q]],
   Text[Style[Row[{"\[Times]",factor}],13,Black],Offset[{-15,-13},tr]]}];

panel[game_,idx_,pts_:None]:=Module[{name,a,b,d,alpha,p,q,m,base,nc,nq,lab,hw,xy},
 {name,a,b,d,alpha}=game;
 hw=pts=!=None;
 m={{a,b},{1,d}};
 nc=ConstantArray[If[d<=b,b/(1+b-a-d),d],2];
 nq=ConstantArray[If[alpha==Pi/4,(1+b)/2,(a+d)/2],2];
 lab=FromCharacterCode[96+idx];
 xy=If[hw,If[idx==1,{.90,.10},{.09,.10}],If[Mod[idx,3]==0,{.89,.89},{.10,.89}]];
 base=ParametricPlot[Evaluate[{{p,1-p}.m.{q,1-q},{p,1-p}.Transpose[m].{q,1-q}}],
   {p,0,1},{q,0,1},PlotPoints->60,MaxRecursion->2,Mesh->None,
   PlotStyle->Directive[RGBColor[.86,.94,.98],Opacity[.45]],
   BoundaryStyle->Directive[RGBColor[.48,.76,.98],AbsoluteThickness[.7]],
   Frame->True,Axes->False,AspectRatio->1,PlotRange->{{-.055,1.055},{-.055,1.055}},PlotRangePadding->None,
   PlotRangeClipping->False,GridLines->{Range[0,1,1/5],Range[0,1,1/5]},GridLinesStyle->Directive[LightGray,Thin],
   FrameTicks->{{Automatic,None},{Automatic,None}},FrameStyle->GrayLevel[.38],
   FrameLabel->{If[hw||idx>3,"Payoff 1",None],If[Mod[idx,3]==1,"Payoff 2",None]},
   LabelStyle->Directive[FontFamily->"Helvetica",14,GrayLevel[.25]],
   PlotLabel->Framed[Style[Row[{name,"   ",Subscript["s",1]," = ",a,",  ",Subscript["s",2]," = ",b,
     ",  ",Subscript["s",4]," = ",d,",  \[Alpha] = ",TraditionalForm[alpha]}],14,GrayLevel[.2]],FrameStyle->None,FrameMargins->{{0,0},{0,8}}],
   ImagePadding->{{48,10},{38,64}},ImageSize->390];
 Show[base,Epilog->{
   If[hw,{},ceRegion[game]],{Blue,PointSize[.014],Point[pairs[game]]},
   Text[Style["\[FivePointedStar]",18,Purple],nc],tag[nc,"C",Purple,{-27,14}],
   If[hw,{cloud[pts,.009],zoom[pts,nq,idx]},{}],
   ring[nq],tag[nq,"Q",Red,If[hw,{30,-23},{27,-16}]],Text[Style["("<>lab<>")",15,GrayLevel[.25]],xy]}]];
Figure2[]:=GraphicsGrid[Partition[MapIndexed[panel[#1,First[#2]]&,games2],3],Spacings->{0,0},ImageSize->1170];
Figure4[]:=Module[{pts=PayoffPoints[]},If[pts===$Failed,Return[$Failed]];
 GraphicsGrid[{Table[panel[games4[[j]],j,pts[[j]]],{j,3}]},Spacings->{0,0},ImageSize->1170]];
End[];
EndPackage[];
