/*
Authored By: Jonathan W. Duggins
Authored On: 2025-09-02
Authored To: ST 430 Case Study #1 - SLR

Change Logs: 

Modified By: JWD
Modified On: 2026-09-01
Modified To: 1. Add additional comments
             2. More clearly separate code that all
                students are responsible for now vs
                what we will cover later vs what is
                covered in other courses (307/445/446)
*/

*Options;
options nodate;
ods noproctitle;

*Library/path setup;
libname st430 "L:\st430\data";

x "cd S:\Documents\Duggins Regression Directory";

*Student Output Destination;
ods pdf file = "Ch2CaseStudy1.pdf" dpi=300 style=sapphire;

*Instructor Output Destinations;
/*ods latex file = "Ch2CaseStudy1.tex";*/
ods listing image_dpi = 300;

title 'Metadata With Variable-Level Metadata in Column Order';
ods select Attributes
           Position; 
proc contents data = st430.legaladv varnum;
run;
title;

title 'Histograms via PROC UNIVARIATE';
proc univariate data = st430.legaladv noprint;
  histogram TotAdvExp--AdvExp6;

run;
title;

title 'Comparative Scatterplots: Y vs Possible X';
proc sgscatter data = st430.legaladv;
  compare y=newwc x=(TotAdvExp NewPI AdvExp6);
run;
title;

title 'SGSCATTER can do both at once!';
proc sgscatter data = st430.legaladv;
   matrix TotAdvExp--AdvExp6 / diagonal=(histogram);
run;
title;

title 'Focus on Desired Model: NewWC ~ AdvExp6';
proc sgplot data = st430.legaladv;
  scatter y = newwc x = advexp6;
run;
title;

proc reg data = st430.legaladv;
    SLR1: model newwc = advexp6;
  run;
quit;

title 'Identify Problematic Points?';
proc sgplot data = st430.legaladv;
  scatter y = newwc x = advexp6 / datalabel=month;
run;
title;

footnote 'WHERE Month < 44';
proc reg data = st430.legaladv
         plots = cooksd(label);
    where month < 44;
    SLR2: model newwc = advexp6;
  run;
quit;
footnote;

proc reg data = st430.legaladv;
    SLR3: model newpi = advexp6;
    output out = Work.CaseStudyModel2
           p = pred_newPI;
  run;
quit;

*Add in predictor**2;
data legalWithSq;
  set st430.legaladv;
  if not missing(AdvExp6) then AdvExp6Sq = AdvExp6**2;
run;

*Refit with my new predictor added in;
proc reg data = legalWithSq;
    MLR1: model newwc = advexp6 advexp6Sq;
  run;
quit;

*Add in other moving totals;
**ST 307 students: this is beyond what you can do
  with a DATA step.;
**ST 445 students: you should *almost* be able to
  do this except for the LAG functions;
**ST 446 students: this should be a piece of cake;
data legalNewTotals(drop = i j s L1-L5);
  set st430.legaladv;
  if not missing(AdvExp6) then AdvExp6Sq = AdvExp6**2;
  
  L1 = lag1(TotAdvExp);
  L2 = lag2(TotAdvExp);
  L3 = lag3(TotAdvExp);
  L4 = lag4(TotAdvExp);
  L5 = lag5(TotAdvExp);

  array lags[5] L1-L5;
  array LagSum[2:5] AdvExp2 AdvExp3 AdvExp4 AdvExp5;
  array LagSumSq[2:5] AdvExp2Sq AdvExp3Sq AdvExp4Sq AdvExp5Sq;

  do i = 2 to 5;
    call missing(s);
    do j = 1 to i;
      if not missing(lags[i]) then s = sum(s,lags[j]);
    end;
    LagSum[i] = s/1000;
    LagSumSq[i] = LagSum[i]**2;
  end;
run;

*What if we tried other moving sums?;
proc sgplot data = legalnewtotals;
  series x = month y = advexp2;
  series x = month y = advexp3;
  series x = month y = advexp4;
  series x = month y = advexp5;
  series x = month y = advexp6;
run;

*Refit the model with the 3-month moving sums;
proc reg data = legalNewTotals(keep = newwc advexp3 advexp3sq);
    MLR3Month: model newwc = advexp3 advexp3Sq;
    output out = MLR3month /*where to save results*/
           p=pred_newwc    /*add yhat to saved results*/
           r=residual      /*add raw residual to saved results*/
           lcl=pi_low ucl=pi_high /*add PI to saved results*/
           lclm = ci_low uclm = ci_high; /*add CI to saved results*/
  run;
quit;

title 'YvsY-hat for 3 Month Total';
proc sgplot data = mlr3month;
  scatter y = pred_newwc x = newwc;
run;
title;

/*Students are not responsible for being able to
  apply any of the Stretch Goals code -- we'll 
  cover this stuff in detail later in the semester.
*/
*Stretch goals -- Nonparametric models!;
proc loess data = st430.legaladv;
  model newwc = advexp6;
run;

proc loess data = st430.legaladv;
  model newwc = advexp6 / degree=2 clm;
run;

*Stretch goals -- scoring our parametric model!;
*Save model info;
proc reg data = legalNewTotals;
    MLR3Month: model newwc = advexp3 advexp3Sq;
    store out=work.mlr3month;
  run;
quit;

*Create new obs based on client request;
data new;
  retain NewWC 25;
  do AdvExp3 = 15 to 60 by 5;
    AdvExp3Sq = AdvExp3**2;
    output;
  end;
run;

*Score the new obs using our model;
proc plm restore = work.mlr3month;
  score data = new 
        out = newout 
        predicted residual;
run;

*Look at STDERR?;
proc plm restore = work.mlr3month;
  score data = new 
        out = newout 
        stderr;
run;

*Look at STDERR?;
proc plm restore = work.mlr3month;
  score data = new out = newout;
  show all;
run;

*repeat with GLM;
proc glm data = legalNewTotals;
    GLM3Month: model newwc = advexp3 advexp3Sq;
    store out=work.glm3month;
  run;
quit;

*See what's in a GLM store;
proc plm restore = work.glm3month;
  show all;
run;

*Score from the GLM fit instead of REG fit;
proc plm restore = work.glm3month;
  score data = new out = newout
        predicted residual
        stderr lclm uclm lcl ucl
          / alpha=.1;
run;

ods pdf close;
/*ods latex close;*/

quit;
