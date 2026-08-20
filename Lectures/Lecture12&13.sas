/*
Authored By: Jonathan W. Duggins
Authored On: 2025-02-26
Authored To: Code for Lecture 13

Change Logs: 

Modified By: JWD
Modified On: 2025-10-07
Modified To: 1. Update file name to new Lecture numbering
             2. Add CLASS statements even though each 
                categorical variable was binary
                          
*/

*Options;
options nodate ;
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
ods pdf file = "Executive Salary Model Selection.pdf" 
        dpi=300 style=sapphire;

title "GLMSELECT with SELECTION=STEPWISE";
title2 "SELECT=AIC STOP=ADJRSQ CHOOSE=SBC";
proc glmselect data=st430.execsal plots=(criteria coefficients);
  class x3 x6 x9;
  model logy=x1|x2|x3|x4|x5|x6|x7|x8|x9|x10@2  
          x1*x1 x2*x2 x4*x4 x5*x5 x7*x7 x8*x8 x10*x10 / hierarchy=single
  selection=stepwise(select=aic stop=adjrsq choose=sbc) 
  stats=(bic fvalue sl) details=summary;
run;
title;

title "GLMSELECT with SELECTION=STEPWISE";
title2 "SELECT=CV STOP=ADJRSQ CHOOSE=SBC";
title3 "CVMETHOD=RANDOM(5) SEED=430"; 
proc glmselect data=st430.execsal plots=(criteria coefficients) seed=430;
  class x3 x6 x9;
  model logy=x1|x2|x3|x4|x5|x6|x7|x8|x9|x10 @2
             x1*x1 x2*x2 x4*x4 x5*x5 x7*x7 x8*x8 x10*x10 / hierarchy=single
        selection=stepwise(select=cv stop=adjrsq choose=sbc) 
        cvmethod=random(5)
        stats=(press) details=summary;
run;
title;
ods pdf close;

proc glm data=st430.execsal;
    class x3;
    model logy=x1 x2 x3|x4 x5 x1*x1;
  run;
quit;


quit;
