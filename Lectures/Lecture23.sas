/*
Authored By: Jonathan W. Duggins
Authored On: 2025-04-17
Authored To: ST 430 Lecture 25

Change Logs: 

Modified By: JWD
Modified On: 2025-11-17
Modified To: - Split Old L25 into L23 and L24
             - Add GLM concepts
             - Switch to horseshoe crab example
             
             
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
ods pdf file = "L23-LogisticRegressionPart1.pdf" 
        dpi=300 style=sapphire;

ods listing image_dpi = 300;

ods graphics / reset=all reset=index(1) width=6in;

title 'Fitting a Simple, Binary Logistic Model';
proc logistic data=st430.crabs 
              plots(only)=(oddsratio);
  model SatYN(event='1') = weight 
      / link=logit
        expb 
        clparm=pl clodds=pl 
        gof;
  *units Weight = .5;
run;
title;

title 'Changing Units for Odds Ratio Estimates';
proc logistic data=st430.crabs 
              plots(only)=(oddsratio);
  model SatYN(event='1') = weight 
      / link=logit
        expb 
        clparm=pl clodds=pl 
        gof;
  units Weight = .5;
run;
title;

ods pdf close;

quit;
