/*
Authored By: Jonathan W. Duggins
Authored On: 2025-10-09
Authored To: Code for Model Selection Case Study

Change Logs: 

Modified By: 
Modified On: 
Modified To: 
             
             
                          
*/

*Options;
options nodate orientation = landscape;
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

ods listing close;
ods pdf file = "Wind Turbine Model Selection.pdf" 
        dpi=300 
        style=sapphire;

title 'Metadata: Observations, Variables, Variable Info';
ods select Attributes
           Variables;
proc contents data = st430.selectiondemo;
run;
title;

title 'Scatterplot Matrix of All Variables';
proc sgscatter data = st430.selectiondemo;
  matrix y x1-x10 / diagonal = (histogram);
run;
title;

title 'Correlation Matrix of Numeric Variables';
ods output PearsonCorr = FullCorr;
proc corr data = st430.selectiondemo noprob;
  var y x1-x8;
run;
title;

*Creating a format for data-driven color-coding;
proc format;
  value corr -1.00 -< -0.67 = "cx7B3294"
             -0.67 -< -0.33 = "cxc2a5cf"
             -0.33 -   0.33 = "cxFFFFBF"
             +0.33 <- +0.67 = "cxA6DBA0"
             +0.67 <- +1.00 = "cx008837"
  ;
run;

*Reproduce the correlation matrix, but color-coded;
title 'Color-Coded Correlation Matrix of Numeric Variables';
proc report data = FullCorr;
  columns variable -- x8;
  define variable / display ' ';
  define x1--x8 / display style=[backgroundcolor=corr.];
run;
title;

title 'Stepwise AIC/Steps=20/SBC';
proc glmselect data = st430.selectiondemo
               plots = (coefficients criteria);
  class x9 x10;
  model y = x1|x2|x3|x4|x5|x6|x7|x8|x9|x10@2 
    / hier = single
      selection = stepwise(select = aic
                           stop = 20
                           choose = sbc)
      stats = (bic press aicc cp)
      details = summary
  ;
run;
title;

%let seed = 10092025;
title "Stepwise CV(5)/ADJRSQ/SBC";
title2 "SEED=&seed"; 
proc glmselect data=st430.selectiondemo 
               plots=(criteria coefficients)
               seed = &seed;
  class x9 x10;
  model y=x1|x2|x3|x4|x5|x6|x7|x8|x9|x10@2  
          / hierarchy=single
            selection=stepwise(select=cv 
                               stop=adjrsq 
                               choose=sbc)
            cvmethod=random(5)
            stats=(aic bic) 
            details=summary;
run;
title;

title "Fitting the Automatically Selected Model";
title2 'Using CV(5)/ADJRSQ/SBC';
proc glm data=st430.selectiondemo;
    class x9 x10;
    model y=x1-x5 x1*x5 x7 x9|x10 x2*x10 / solution;
  run;
quit;
title;

title "Fitting the Manually Selected Model";
proc glm data=st430.selectiondemo;
    class x9 x10;
    model y=x1-x5 x7 x9|x10 / solution;
  run;
quit;
title;

title "Fitting An Alternative Model";
proc glm data=st430.selectiondemo;
    class x9 x10;
    model y=x1-x5 x7 x9 x9*x10 / solution;
  run;
quit;
title;

title 'Revisit Stepwise AIC/Steps=20/SBC with no Hierarchy';
proc glmselect data = st430.selectiondemo
               plots = (coefficients criteria);
  class x9 x10;
  model y = x1|x2|x3|x4|x5|x6|x7|x8|x9|x10@2 
    / hier = none
      selection = stepwise(select = aic
                           stop = 20
                           choose = sbc)
      details = summary
  ;
run;
title;

ods pdf close;
ods listing;

quit;
