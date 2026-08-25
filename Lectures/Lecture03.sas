/*
Programmed by: Jonathan W. Duggins
Programmed on: 2025-01-13
Programmed to: Lecture 3 example code

Modified by: 
Modified on: 
Modified to: 
             
             
*/

/*set my working directory*/
x "cd S:\Documents\TEACHING\2024-2025\02 - Spring 2025\ST 430\lectures";

/*set my ST430 library for accessing class data*/
libname st430 "L:\st430\data";

/*Set options for my program*/
ods noproctitle; /*no PROC names in the title*/
options nodate;  /*no date/time in header*/

ods pdf file="AdSalesTests.pdf" dpi = 300;
title "SLR Fit With Some Tests";
proc reg data = st430.AdSalesRev plots = none;
    SLR: model rev = ad;          /*model I want to fit*/
    Slope1: test ad = 1;          /*test if slope=1*/
    Slope0: test ad = 0;          /*test if slope=0*/
    Both0:  test intercept,ad;    /*test if int=0 AND slope=0*/
    Ident:  test intercept,ad=1;  /*test if int=0 AND slope=1*/
    ShowWork: test ad=1 / print;  /*PRINT adds info to output*/
  run;
quit;
title;
ods pdf close;

ods output TestCov = CovarianceMatrices /*Save covariance matrices from PRINT*/
           TestAnova = TestResults;     /*Save test results from TEST*/
proc reg data = st430.AdSalesRev plots = none;
    SLR: model rev = ad;
    Slope1: test ad = 1;
    Slope0: test ad = 0;
    Both0:  test intercept,ad;
    Ident:  test intercept,ad=1;
    ShowWork: test ad=1 / print;
  run;
quit;

quit;
