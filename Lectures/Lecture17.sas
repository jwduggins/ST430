/*
Authored By: Jonathan W. Duggins
Authored On: 2025-10-23
Authored To: ST 430 Lecture 17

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
*x "cd S:\Duggins Regression Directory";
x "cd L:\st430\results";
ods pdf file = "L17-Multicollinearity.pdf" 
        dpi=300 
        style=sapphire;

options orientation = landscape;

ods graphics / reset width = 6in imagename = "GasScatter";
proc sgscatter data = st430.gasmileage;
  matrix Displace HP Torque CompRatio rAxleRatio Carb Weight;
run;

ods select ParameterEstimates CorrB;
proc reg data = st430.gasmileage plots=none;
    model mpg = Displace HP Torque CompRatio rAxleRatio Carb Weight / corrb vif tol;
  run;
quit;

ods select ParameterEstimates CollinDiagNoInt;
proc reg data = st430.gasmileage plots=none;
    model mpg = Displace HP Torque CompRatio rAxleRatio Carb Weight / collinoint;
  run;
quit;

ods select ParameterEstimates CollinDiagNoInt;
proc reg data = st430.gasmileage plots=none;
    model mpg = HP CompRatio rAxleRatio Carb Weight / collinoint;
  run;
quit;

ods select ParameterEstimates CollinDiagNoInt;
proc reg data = st430.gasmileage plots=none;
    model mpg = HP CompRatio rAxleRatio Weight / vif collinoint;
  run;
quit;

proc glmselect data = st430.gasmileage
               plots = (coefficients criteria)
               seed = 1001;
  class TranType;
  model mpg = TranType HP CompRatio rAxleRatio Weight
    / selection = stepwise(select = cv
                           stop = 10
                           choose = sbc)
      cvmethod = random(8)
      details = summary
  ;
run;

proc glm data = st430.gasmileage;
    model mpg = weight;
  run;
quit;

ods pdf close;

quit;
