/*
Authored By: Jonathan W. Duggins
Authored On: 2025-03-17
Authored To: ST 430 Lecture 20

Change Logs: 

Modified By: JWD
Modified On: 2025-10-28
Modified To: Updated for Lecture 18
             
             
*/

*Options;
options nodate;
ods noproctitle;

*Library/path setup;
libname st430 "L:\st430\data";

*Student Output Destination;
/***
  NOTE: You must choose your own working directory.
    You do not have access to my drive, so make 
    sure the path in the X statement works on 
    your machine!
***/
x "cd S:\Duggins Regression Directory";
ods pdf file = "L18-DiagnosticsPart1.pdf" 
        dpi=300 style=sapphire;

ods listing image_dpi = 300;
ods graphics / reset width = 6in imagename = "OlympicScatter";
proc sgplot data = st430.olympic;
  scatter x=fat y=chol / legendlabel="Observed";
  scatter x=fatstd y=cholstd / x2axis y2axis legendlabel="Standardized";
  xaxis label="Average Daily Saturated Fat (mg)";
  yaxis label="Cholesterol (mg/L)";
  x2axis label = "Standardized Fat";
  y2axis label = "Standardized Cholesterol";
  keylegend / position=bottomright location=inside down=2;
run;

ods graphics / reset width=6in;
proc reg data = st430.olympic 
         plots(only label) = (residuals(smooth)
                              residualbypredicted);
    MLR: model chol=fat fatsq;
  run;
    SLR: model chol = fat;
  run;
quit;

ods graphics / reset width=6in imagename="OlympicWithQuadFit";
proc sgplot data = st430.olympic;
  scatter x=fat y=chol;
  reg x=fat y=chol / degree=2;
run;

ods graphics / reset width=6in imagename="OlympicWithLinearFit";
proc sgplot data = st430.olympic;
  scatter x=fat y=chol;
  reg x=fat y=chol / degree=1;
run;

ods graphics / reset=all reset=index(2) width=6in;
  /*I'm resetting the index so that graphs with the same
    name don't overwrite each other. That way you can
    run the whole program and still have all the results.
    Also helpful so that all graphs created by a PROC have
    the same index in the file name!*/
title 'Predictor: log(fat)';
proc reg data = st430.olympic 
         plots(only label) = (residuals(smooth)
                              residualbypredicted);
    LogFat: model chol = logfat;
  run;
quit;
title;

title 'Predictor: exp(-fat/500)';
proc reg data = st430.olympic 
         plots(only label) = (residuals(smooth)
                              residualbypredicted);
    ExpFat: model chol = expfat;
  run;
quit;
title;

title 'Predictor: 1/fat';
proc reg data = st430.olympic 
         plots(only label) = (residuals(smooth)
                              residualbypredicted);
    InvFat: model chol = invfat;
  run;
quit;
title;

ods graphics / reset width = 6in imagename = "CoffeeScatter";
proc sgplot data = st430.coffee2;
  styleattrs datasymbols=(circlefilled diamondfilled);
  scatter x=price y=demand / group = ad;
  keylegend / position=bottomleft location=inside down=2;
run;

ods graphics / reset=all reset=index(5) width=6in;
proc reg data = st430.coffee2 
         plots(only label) = (residuals(smooth)
                              residualbypredicted
                              partial);
    model demand = price ad / partial;
  run;
quit;

proc reg data = st430.coffee2 
         plots(only label) = (residuals(smooth)
                              residualbypredicted 
                              partial);
    model demand = invprice ad / partial;
  run;
quit;

ods graphics / reset=all reset=index(7) width=6in;
proc transreg data = st430.coffee2 
              detail short
              plots=(all);
  model boxcox(demand / lambda=-2 to 2 by .25 
                        convenient) 
          = identity(price ad);
run;

proc transreg data = st430.coffee2 plots=all;
  model identity(demand) = power(price / parameter = -1.2)
                           identity(ad);
run;

ods pdf close;

quit;
