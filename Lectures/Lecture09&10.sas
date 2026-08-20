/*
Authored By: Jonathan W. Duggins
Authored On: 2025-02-03
Authored To: St 430 MLR Case Study #1

Change Logs: 

Modified By: JWD
Modified On: 2025-02-07
Modified To: Add comments, remove code
             Duggins used to produce output
             for class -- Only PDF produced now.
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
ods pdf file = "Ch4CaseStudy1.pdf" 
        dpi=300 style=sapphire;

*Look at the data set: what variables are
 present, what kinds of variables are there,
 how many records?;
title 'Metadata: Observations, Variables, Variable Info';
ods select Attributes
           Variables;
proc contents data = st430.tampaSales4;
run;
title;

*Graphically inspect the data - univariate and bivariate;
ods graphics / reset width=5in;
title 'Graphical Investigation';
proc sgscatter data = st430.tampaSales4;
   matrix Sales Land Improve NbrhdNum / diagonal=(histogram);
run;
title;

*Look at univariate and bivariate numerical summaries;
title 'Correlation Investigations';
proc corr data = st430.tampasales4 pearson spearman;
  var sales land improve;
run;
title;

*Fit Model 1: Sales = intercept + improve + land;
title 'Model 1: First Order Additive Model';
title2 'Constant Intercept and Slope for all Neighborhoods';
proc glm data = st430.tampasales4;
    model sales = improve land / solution;
        /*the SOLUTION option prints out the table of
          parameter estimates. In PROC REG this is
          automatic, but in GLM we have to request it*/
  run;
quit;
title;

*Decide if there is graphical evidence of a neighborhood effect;
*Density plots, box plots, reg plots are all good tools to
 be able to use.;
title 'Neighborhood Effect? - Density Plot';
proc sgplot data = st430.tampasales4;
  density sales / group = Nbrhd;
  xaxis values = (0 to 4000 by 500);
  keylegend / location=inside position = topright 
              title='Neighborhood'
              across=2;
run;
title;

title 'Neighborhood Effect? - Box Plot';
proc sgplot data = st430.tampasales4;
  vbox sales / group = Nbrhd;
  keylegend / location=inside position = topleft 
            title='Neighborhood'
            down=2;
run;
title;

title 'Neighborhood Effect? - Reg Plot with Land';
proc sgplot data = st430.tampasales4;
  reg y=sales x=land / group = nbrhd;
  keylegend / location=inside position = topleft 
            title='Neighborhood'
            down=4;
run;
title;

title 'Neighborhood Effect? - Reg Plot with Improve';
proc sgplot data = st430.tampasales4;
  reg y=sales x=improve / group = nbrhd;
  keylegend / location=inside position = topleft 
            title='Neighborhood'
            down=4;
run;
title;

*Fit Model 2: adding in Nbrhd;
title 'Model 2: First Order Additive Model';
title2 'Adjusted Intercept for all Neighborhoods';
proc glm data = st430.tampasales4;
    class nbrhd;
    model Sales = land improve nbrhd / solution xpx inverse;
          /*XPX prints the augmented (X^T X) matrix and 
            INVERSE provides (X^T X)^-1, beta-hat, and SSE*/
  run;
quit;
title;

/*This was the end of Day 1 on the Case Study*/

/*Revisit the model to:
    - Use REF= to change reference group
    - Use STORE to store model for predictions
*/
title 'Model 2: First Order Additive Model';
title2 'Adjusted Intercept for all Neighborhoods';
title3 'Reference = Cheval';
ods select MatrixRepresentation XPX InvXPX
           ParameterEstimates;
proc glm data = st430.tampasales4;
    class nbrhd(ref='CHEVAL');
    model Sales = land improve nbrhd / solution xpx inverse;
    store out = work.model2;
  run;
quit;
title;

/*Predictions using PROC PLM require a data set with
  the new data in it. If you've only had ST 307 so far,
  put in the data however you feel comfortable -- probably
  PROC IMPORT with a raw file or a DATA step where you
  just type the data right in. 

  For those of you who've had ST 445 already, it is a lot
  easier. RETAIN+LENGTH+DO loop gets the job done quickly!

  That said building data like this is ***not*** an expected
  part of ST 430. I'm just being transparent in showing you
  how it's done. For assessments like a homework assignemnt,
  I would just give you the data.*/
data check;
  retain land 50 improve 100;
  length nbrhd $ 10;
  do nbrhd = "CHEVAL", "DAVISISLE", "HUNGREEN", 'TOWN&CTY';
    output;
  end;
run;

/*Use PLM to get whatever I need from the model*/
proc plm restore = work.model2;
  score data = check    /*where is the new data?*/
        out = ParmCheck /*where do you want to save new stuff?*/
        predicted       /*what new stuff do you want computed?*/
  ;
run;

*Fit Model 3: Add some interactions;
title 'Model 3: First Order Interaction Model';
title2 'Adjusted Intercept & Slope for all Neighborhoods';
proc glm data = st430.tampasales4;
    class nbrhd;
    model Sales = land improve nbrhd
                  land*nbrhd improve*nbrhd / solution;
  run;
quit;
title;

*Fit Model 4: Add more interactions;
title 'Model 4: First Order Interaction Model';
title2 'Adjusted Intercept, Slope, & Interaction for all Neighborhoods';
proc glm data = st430.tampasales4;
    class nbrhd;
    model Sales = land improve 
                  land*improve
                  nbrhd
                  land*nbrhd improve*nbrhd
                  land*improve*nbrhd / solution;
  run;
quit;
title;

*Shorter way to include all interactions;
title 'Model 4: Alternative Syntax';
proc glm data = st430.tampasales4;
    class nbrhd;
    model Sales = land|improve|nbrhd / solution;
  run;
quit;
title;

/*Not expected of anyone who hasn't already taken ST 445.

  If you want to comapre a bunch of models, it takes a 
  bit more programming. If you were doing this a lot,
  you'd take the time to save the important results from 
  each of Models 1 through 4, put them in a data set
  together, then do the computations.

  That's a little overkill for one project and one set of
  models, so I just copied all the stuff from the outputs
  by hand. Not my favorite approach, but it works here.
*/
data nestedChecks;
  *Key stats for each model: R^2, SSE, and df;
  array modelstats[4,4] _temporary_ (0.9657 4891514.3  2 457
                                     0.9674 4652452.3  5 454
                                     0.9697 4318837.0 11 448
                                     0.9701 4271362.4 15 444);

  *Compute all possible test of nested models;
  do ModelA = 1 to 4;
    *Define R^2 as a variable;
    r2 = modelStats[ModelA,1];
    *Compute adj-R^2;
    adjR2 = 1- (1-r2)*(modelstats[modelA,3]+modelstats[modelA,4])/modelStats[modelA,4];

    *Start a loop to compare current model (ModelA) to 
     some model it is nested in. E.g., 1 is nested in 
     2, 3, and 4 but Model 3 is only nested in Model 4.;
    do ModelB = ModelA+1 to 4;
        *Compute pieces needed for F statistic;
        SSEdiff = modelstats[ModelA,2]-modelstats[ModelB,2];
        dfDiff = modelstats[ModelA,4]-modelstats[ModelB,4];
        MSEfull = modelstats[ModelB,2]/modelstats[ModelB,4];

        *Compute F statistic and p-value;
        fseq = (SSEdiff/dfDiff)/MSEfull;
        pseq = 1 - cdf('f',fseq,dfdiff,modelstats[ModelB,4]);
        output;
    end;
  end;

  keep model: r2 adjr2 f: p:;
run;

/*Make it pretty -- also a ST 445 thing :)*/
title 'Look at the Tests of Nested Models';
proc report data = nestedChecks;
  column ModelA r2 adjr2 ModelB,(Fseq pSeq);
  define ModelA / group 'ModelA: Reduced Model';
  define R2  / analysis mean 'R^2' format=6.4;
  define adjR2  / analysis mean 'Adj-R^2' format=6.4;
  define ModelB / across 'ModelB: Full Model';
  define Fseq / analysis sum format=5.2;
  define pSeq / analysis sum format=pvalue6.4;
run;
title;

*Model 3 was the "best", so store it for future use;
ods pdf exclude all;
proc glm data = st430.tampasales4;
    class nbrhd;
    model Sales = land improve nbrhd
                  land*nbrhd improve*nbrhd;
    store out = work.model3;
  run;
quit;
ods pdf exclude none;

*Re-estimate our values usign our "best" model;
proc plm restore = work.model3;
  score data = check out = ParmCheck
        predicted;
run;

*Print out our predictions;
title 'Predictions from Model 3';
proc print data = parmcheck;
run;
title;

ods pdf close;


*For anyone who wants to see how to compute
   those inverses for yourself! This is from
   ST 446, not ST 445 though. :)  ;
/*proc iml;*/
/*  x = {1 0 0 0 1,*/
/*       1 0 1 0 0,*/
/*       1 0 0 1 0,*/
/*       1 1 0 0 0};*/
/**/
/*  xtx = t(x)*x;*/
/**/
/*  g2 = sweep(xtx);*/
/*  print x,xtx,g2;*/
/*quit;*/

quit;
