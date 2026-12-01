/*
Authored By: Jonathan W. Duggins
Authored On: 2025-11-24
Authored To: ST 430 Lecture 25

Change Logs: 

Modified By: 
Modified On: 
Modified To: 
             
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
ods pdf file = "L25-LogisticRegressionCaseStudy.pdf" 
        dpi=300 style=sapphire;

ods listing close;

ods graphics / reset width=6in;

title;

ods output ParameterEstimates = Parms(keep = variable estimate);
proc logistic data = st430.shuttle 
              plots(only) = roc
              rocoptions(id=prob);
  model thermD(event='1') = temp 
          / link = logit
            expb
            clodds = pl 
            gof 
            ctable pprob=.25 .5
            outroc = rocstats;
  store out = ShuttleFit;
run;

proc plm restore = ShuttleFit;
  score data = st430.Challenger
        out = st430.ShuttlePredict
        predicted stderr
        residual
        lclm uclm / ilink
  ;
run;

data calc;
  Temp = (-15.0429)/(-0.2322);
run;


ods pdf close;

quit;
