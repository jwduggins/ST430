/*
Authored By: Jonathan W. Duggins
Authored On: 2025-03-31
Authored To: ST 430 Lecture 22

Change Logs: 

Modified By: JWD
Modified On: 2025-11-04
Modified To: 1. update to new lecture sequence/content--now #20
             2. Add code for creating format and graphs associated
                with the motivational examples too
             
             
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
ods pdf file = "L20-UnusualPoints.pdf" 
        dpi=300 style=sapphire;

ods listing image_dpi = 300;

proc format;
  value binYN 0 = 'No'
              1 = 'Yes';
run;

ods listing image_dpi = 300;
ods graphics / reset width=6in attrpriority=none imagename="UnusualScatter";
proc sgpanel data = work.unusual noautolegend;
  styleattrs datasymbols=(circlefilled trianglefilled)
             datacontrastcolors=(cx7570B3 cxD95F02);
  panelby Xoutlier Youtlier / layout=lattice;
  scatter x=x y=y / group = flag;
  reg x=x y=y / nomarkers lineattrs=(color=cxD95F02);
  lineparm slope=5.11687 x=0 y=1.73218 / lineattrs=(thickness=2 pattern=2 color=cx7570B3);
  format Xoutlier Youtlier binYN.;
run;

ods graphics / reset width=6in attrpriority=none imagename="UnusualScatterLabel";
proc sgpanel data = work.unusual noautolegend;
  styleattrs datasymbols=(circlefilled trianglefilled)
             datacontrastcolors=(cx7570B3 cxD95F02);
  panelby Xoutlier Youtlier / layout=lattice;
  scatter x=x y=y / group = flag;
  text x=xtext y=ytext text=text / textattrs = (color=cxD95F02 size=11pt);
  reg x=x y=y / nomarkers lineattrs=(color=cxD95F02);
  lineparm slope=5.11687 x=0 y=1.73218 / lineattrs=(thickness=2 pattern=2 color=cx7570B3);
  format Xoutlier Youtlier binYN.;
run; 

proc reg data = work.unusual plots=none;
    by scenario;
    model y = x;
    output out = Work.UnusualStats 
            p=yhat
            h=h
            r=e
            student=r
            rstudent=t
            press=press
            cookd=cookd
            dffits=dffit
    ;              
  run;
quit;

ods graphics / reset width=6in attrpriority=none imagename="UnusualLeverage";
proc sgplot data = Work.UnusualStats noautolegend;
  styleattrs datasymbols=(circlefilled trianglefilled)
             datacontrastcolors=(cx7570B3 cxD95F02);
  by Scenario Xoutlier Youtlier;
  scatter x=x y=y / group = flag datalabel = h;
  text x=xtext y=ytext text=text / textattrs = (color=cxD95F02 size=11pt);
  reg x=x y=y / nomarkers lineattrs=(color=cxD95F02);
  lineparm slope=5.11687 x=0 y=1.73218 / lineattrs=(thickness=2 pattern=2 color=cx7570B3);
  inset 'n=20 :: Extreme: 0.300 Potential: 0.200'
        'n=21 :: Extreme: 0.286 Potential: 0.190' / position = bottomright;
  format h 5.3 xoutlier youtlier binYN.;
run;

ods graphics / reset width=6in attrpriority=none imagename="UnusualStandard";
proc sgplot data=Work.UnusualStats;
  by Scenario Xoutlier Youtlier;
  histogram r;
  density r / type=normal;
  density r / type=kernel;
  format xoutlier youtlier binYN.;
  keylegend / position=topleft location=inside down=2;
run;

ods graphics / reset width=6in attrpriority=none imagename="UnusualStudent";
proc sgplot data=Work.UnusualStats;
  by Scenario Xoutlier Youtlier;
  histogram t;
  density t / type=normal;
  density t / type=kernel;
  format xoutlier youtlier binYN.;
  keylegend / position=topleft location=inside down=2;
run;

ods graphics / reset width = 6in imagename = "FastFoodScatter";
proc sgplot data = st430.FastFood;
  scatter x=traffic y=sales / datalabel=Obs;
run;

ods graphics / reset width = 6in imagename = "FastFoodGroupScatter";
proc sgplot data = st430.FastFood;
  styleattrs datasymbols=(circlefilled squarefilled trianglefilled diamondfilled)
             datacontrastcolors=(cxE41A1C cx377EB8 cx4DAF4A cx984EA3);
  scatter x=traffic y=sales / group = city datalabel=Obs;
  keylegend / location=inside position = bottomright across=4;
run;

ods graphics / reset=all reset=index(1) width=6in;
proc reg data = st430.FastFood
         plots(only label) = (dffits 
                              dfbetas
                              cooksd
                              rstudentbyleverage
                              rstudentbypredicted);
    model sales = traffic CityDum1 CityDum2 CityDum3;
  run;
quit;

ods pdf close;

quit;
