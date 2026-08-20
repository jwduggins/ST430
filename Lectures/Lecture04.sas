/*
Programmed by: Jonathan W. Duggins
Programmed on: 2025-01-13
Programmed to: Lecture 4 example code

Modified by: 
Modified on: 
Modified to: 
             
             
*/

/*set my working directory*/
x "cd S:\Documents\TEACHING\2024-2025\02 - Spring 2025\ST 430\lectures";

/*set my ST430 library for accessing class data*/
libname st430 "L:\st430\data";

/*Set options for my program*/
ods noproctitle; /*no PROC names in the title*/
options nodate;  /*no date/time in header*/

ods pdf file="AdSalesTests.pdf" dpi = 300;
proc reg data = st430.AdSalesRev plots=none;
    slr: model rev = ad;
    output out = modelout /*create a data set with some model variables*/
           p=pred;        /*add y-hats to the data set*/
  run;
quit;

*set my graphics properties;
ods listing dpi=300;
ods graphics / reset width = 4in imagename="SalesYvsYhat";
proc sgplot data = modelout noborder;
  scatter y = pred x = rev / markerattrs=(color=blue symbol=squarefilled);
  inset "R^2 = 0.8167" / textattrs = (size = 12pt);
  xaxis label="Observed Revenue (Y)" labelattrs=(size=14pt)
        valueattrs=(size=12pt);
  yaxis label="Predicted Revenue (Y-hat)" labelattrs=(size=14pt)
        valueattrs=(size=12pt);
run;

*bare-bones code for fitting SLR and getting yhats;
proc reg data = st430.oj;
  model sweet=pectin;
  output out = ojOut p=Yhat;
quit;

*set options for, and create, my yhat-vs-y plot;
ods graphics / reset width=4in imagename = "OJYvsYhat";
proc sgplot data = ojOut;
  scatter y = yhat x = sweet;
run;

ods pdf close;

quit;
