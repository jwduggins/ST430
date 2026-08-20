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
             - Add nested model tests
             - Add scoring w/o and w/ ILINK
             - Add AUCROC and Youden's J
             - Add (quasi-)complete separation
             
             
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
ods pdf file = "L24-LogisticRegressionPart2.pdf" 
        dpi=300 style=sapphire;

ods listing close;

ods graphics / reset width=6in;

title;
proc logistic data = st430.crabs plots=none;
  class color(ref='4') spine(ref='1') / param=glm;
  model satyn(event='1') = width color spine 
          / link = logit;
run;

ods pdf select FitStatistics(persist) GlobalTests(persist);
ods output GlobalTests = TestFull;
proc logistic data = st430.crabs plots=none;
  class color(ref='4') spine(ref='1') / param=glm;
  model satyn(event='1') = width|color|spine 
          / link = logit;
run;

ods pdf startpage = never;
ods output GlobalTests = TestMain;
proc logistic data = st430.crabs plots=none;
  class color(ref='4') spine(ref='1') / param=glm;
  model satyn(event='1') = width color spine 
          / link = logit;
run;

ods output GlobalTests = TestSingle;
proc logistic data = st430.crabs plots=none;
  model satyn(event='1') = width
          / link = logit;
run;

ods pdf select all;

data Nest(drop=test -- probchisq);
  set TestFull(in=Full)
      TestMain(in=Main)
      TestSingle(in=Single) end=last;
  where lowcase(Test) eq 'likelihood ratio';
  retain LRTFull dfFull LRTMain dfMain LRTSingle dfSingle;
  if Full=1 then do;
      LRTFull=ChiSq;
      dfFull=df;
    end;
    else if Main=1 then do;
      LRTMain=ChiSq;
      dfMain=df;
    end;
    else if Single=1 then do;
      LRTSingle=ChiSq;
      dfSingle=df;
    end;
  if last=1;
  MainVsFull = LRTFull-LRTMain;
  dfMvF = dfFull-dfMain;
  SingleVsMain = LRTMain - LRTSingle;
  dfSvM = dfMain-dfSingle;
  pMainVsFull = cdf('chisq',MainVsFull,dfMvF);
  pSingleVsMain = cdf('chisq',SingleVsMain,dfSvM);
run;

proc print data = Nest;
  var MainVsFull dfMvF pMainvsFull;
run;

proc print data = Nest;
  var SingleVsMain dfSvM pSingleVsMain;
run;

ods startpage = yes;

title 'Probability Cutoffs, Confusion Matrices, and AUCROC';
proc logistic data = st430.crabs plots(only)=roc;
  model satyn(event='1') = width
          / link = logit 
            ctable pprob=.5 .7 .9 0.6288892119
            rocci
            outroc=rocstats;
run;
title;

title 'Storing our Logistic Model';
proc logistic data = st430.crabs plots=none;
  model satyn(event='1') = width
          / link = logit;
  store out = CrabStore;
run;
title;

title 'Restoring our Logistic Model';
proc plm restore = CrabStore;
  score data = st430.crabsnovel
        out = CrabPredict
        predicted stderr
        residual
        lclm uclm;
  ;
run;
title;

title 'Restoring our Logistic Model';
title2 'ILINK Applied';
proc plm restore = CrabStore;
  score data = st430.crabsnovel
        out = CrabPredict
        predicted stderr
        residual
        lclm uclm / ilink
  ;
run;
title;

title 'Stepwise Selection via PROC LOGISTIC';
proc logistic data = st430.crabs plots=none;
  class color(ref='4') spine(ref='1') / param=glm;
  model satyn(event='1') = width|color|spine 
          / link = logit selection=stepwise;
run;
title;

title 'Checking out Complete Separation';
proc logistic data = st430.compsep;
  model y = x1 x2;
run;
title;

title 'Checking out Quasi-Complete Separation';
proc logistic data = st430.quasisep;
  model y = x1 x2;
run;
title;

ods pdf close;
quit;
