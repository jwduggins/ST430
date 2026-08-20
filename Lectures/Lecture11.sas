/*
Authored By: Jonathan W. Duggins
Authored On: 2025-02-13
Authored To: ST 430 Lecture 11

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

*My workding directory;

options formdlim = "!";
/*Looking at nested model tests*/

*Fit the reduced model;
proc reg data = st430.gtsolar;
    SLR: model flux = insolation;
  run;
quit;

*Fit the full model;
proc reg data = st430.gtsolar;
    MLR: model flux = insolation 
                      northpos eastpos southpos;
  run;
quit;

*Read the info from the anova tables and 
 compute F and p;
data ftest;
  fobs = ((8898.14809 - 1601.89866)/(27-24))/66.74578;
  p = 1 - cdf('f',fobs,3,24);
  format p pvalue7.4;
run;
*******************************************************;

/*Investigate what PLM is doing*/

*Fit a model with GLM so we get all the good stuff;
proc glm data = st430.gtsolar;
    MLR: model flux = insolation 
                      northpos eastpos southpos;
    store out = work.full;
      *This STORE statement saves computational
       information about the model;
  run;
quit;

*What info, exactly, is saved?;
proc plm restore = work.full;
  show all;
run;

*Create a data set with some observations
 so we can do some predicting;
data new;
  set st430.gtsolar(obs = 10);
    *To quickly create some obs during 
     class I just grabbed some from the
     original data!;
run;

*Apply our stored info to our new data;
proc plm restore = work.full;
  score data = new        /*where is the new data?*/
        out = PLMpractice /*where do you want to save new stuff?*/
        predicted         /*what new stuff do you want computed?*/
        residual
        lclm uclm
        lcl ucl
  ; 
run;
*******************************************************;

quit;
