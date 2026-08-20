/*
Authored By: Jonathan W. Duggins
Authored On: 2025-03-27
Authored To: ST 430 Lecture 21

Change Logs: 

Modified By: JWD
Modified On: 2025-10-30
Modified To: Updated for Lecture 19
             
             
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
x "cd L:\st430\Results";
ods pdf file = "L19-DiagnosticsPart2.pdf" 
        dpi=300 style=sapphire;

ods listing image_dpi = 300;
ods graphics / reset width = 6in imagename = "SocialScatter";
proc sgplot data = st430.Social;
  scatter x=YrsExp y=Salary;
  xaxis label="Years of Experience";
  yaxis label="Salary" valuesformat=dollar8.;
run;

ods graphics / reset=all reset=index(7) width=6in;
proc reg data = st430.social
         plots(only label) = (residualhistogram
                              qq
                              residuals(smooth)
                              residualbypredicted);
    model salary = yrsExp;
  run;
quit;

ods graphics / reset=all reset=index(8) width=6in;
ods select heterotest;
proc model data=st430.social;
    parms b0 b1 b2;
    Salary = b0 + b1*YrsExp;
    fit Salary / white 
                 pagan=(yrsexp);
  run;
quit;

ods graphics / reset=all reset=index(9) width=6in;
proc transreg data = st430.social 
              detail short
              plots=(all);
  model boxcox(salary / lambda=-2 to 2 by .02 
                        convenient) 
          = identity(YrsExp);
run;

ods graphics / reset=all reset=index(10) width=6in;
proc reg data = st430.social
         plots(only label) = (residuals(smooth)
                              residualhistogram
                              qq
                              residualbypredicted);
    model LogSal = yrsExp;
  run;
quit;

ods graphics / reset=all reset=index(11) width=6in;
ods select heterotest;
proc model data=st430.social;
    parms b0 b1 b2;
    LogSal = b0 + b1*YrsExp;
    fit LogSal / white 
                 pagan=(yrsexp);
  run;
quit;

ods graphics / reset width=6in imagename="SalesScatter";
proc sgplot data = st430.sales35;
  scatter x = t y = sales;
run;

ods graphics / reset=all reset=index(12) width=6in;
proc reg data = st430.sales35
         plots(only) = (diagnostics);
    model sales = t / dwprob ;
  run;
quit;

ods select parameterestimates;
proc arima data=st430.sales35;
    identify var=sales crosscorr=t;
    estimate p=1 input=t;
  run;
quit;

ods pdf close;

quit;
