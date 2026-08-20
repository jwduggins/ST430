/*
Authored By: Jonathan W. Duggins
Authored On: 2025-04-14
Authored To: ST 430 Lecture 24

Change Logs: 

Modified By: JWD
Modified On: 2025-11-12
Modified To: - Update to L22 not L24
             - Add lambda vs RMSE graph
             
             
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
x "cd S:\Documents\Duggins Regression Directory";
ods pdf file = "L22-PenalizedRegression.pdf" 
        dpi=300 style=sapphire;

ods listing image_dpi = 300;

ods graphics / reset=all reset=index(1) width=6in;

title 'Initial Model Fit and Checks';
proc reg data = st430.Cigar;
    model co = tar nicotine weight / 
          vif collinoint;
  run;
quit;
title;

title 'Model Fit with Ridging';
proc reg data = st430.Cigar 
         outest=Ridging;
    model co = tar nicotine weight / 
            ridge=(0 to .25 by 0.002)
    ;
  run;
quit;
title;

title 'Printout of Some Ridge Results';
proc print data = ridging(obs=6);
run;
title;

title 'Graph of lambda vs RMSE';
proc sgplot data = ridging;
  scatter x=_ridge_ y = _rmse_ / markerattrs=(symbol=circlefilled);
run;
title;

title 'LASSO Results';
proc glmselect data = st430.Cigar;
    model co = tar nicotine weight /
        selection=lasso
        details = summary;
  run;
quit;
title;

title 'Hybrid LASSO Results';
proc glmselect data = st430.Cigar;
    model co = tar nicotine weight /
        selection=lasso(lscoeffs);
  run;
quit;
title;

title 'Elastic Net with Details';
proc glmselect data = st430.Cigar;
    model co = tar nicotine weight /
        selection=elasticnet(enscale 
                             showl2search
                             l2low=0 
                             l2high=.25 
                             l2steps=50);
  run;
quit;
title;

ods select ParameterEstimates(persist);
title 'Comparing Parameter Estimates';
title2 'Ridge';
proc reg data = st430.Cigar outest=Ridging;
    model co = tar nicotine weight / ridge=(0 to .25 by 0.002);
  run;
quit;

title2 'LASSO Only';
proc glmselect data = st430.Cigar;
    model co = tar nicotine weight /
        selection=lasso;
  run;
quit;

title2 'LASSO Hybrid with LSCOEFFS';
proc glmselect data = st430.Cigar;
    model co = tar nicotine weight /
        selection=lasso(lscoeffs);
  run;
quit;

title2 'Elastic Net';
proc glmselect data = st430.Cigar;
    model co = tar nicotine weight /
        selection=elasticnet(enscale
                             l2low=0 l2high=.25 
                             l2steps=50);
  run;
quit;
title;
ods select all;


ods pdf close;

quit;
