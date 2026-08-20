/*
Authored By: Jonathan W. Duggins
Authored On: 2025-01-29
Authored To: Lecture 08 Code

Change Logs: 
*/

*Options;
options nodate;
ods noproctitle;

*Library/path setup;
libname st430 "L:\st430\data";

x "cd S:\Duggins Regression Directory";

*Student Output Destination;
ods pdf file = "Lecture08Examples.pdf" dpi=300 style=sapphire;

*Instructor Output Destinations;
ods latex file = "Lecture08Examples.tex";
ods listing image_dpi = 300;

ods graphics / reset width = 5in imagename="CostVsWeightDistance";
title 'Comparative Scatterplots: Y vs Possible X';
proc sgscatter data = st430.express;
  compare y=cost x=(weight distance);
run;
title;

ods exclude NObs;
proc reg data = st430.express plots=none;
    Complete: model cost = weight wt2
                           distance dist2
                           wtDist / clb;
    ModelTest1: test wt2=dist2=wtdist=0;
    ModelTest2: test distance=dist2=0;
  run;
    FirstOrder: model cost = weight distance / clb;
  run;
quit;

*I promised to add the _contour plot_ so you could 
 see the effect of the curvature/interaction on
 the results;
ods graphics / reset width = 5in imagename="Full2ndOrderContour";
proc glm data = st430.express plots(only) = contourfit;
    Complete: model cost = weight weight*weight
                           distance distance*distance
                           weight*distance;
  run;
quit;
ods pdf close;
ods latex close;

quit;
