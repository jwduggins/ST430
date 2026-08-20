/*
Programmed by: Jonathan W. Duggins
Programmed on: 2025-01-08
Programmed to: Lecture 2 example code

Modified by: JWD
Modified on: 2025-01-09
Modified to: Add RTF usage example along with PDF
             Add ODS SELECT usage example
             
*/

/*set my working directory*/
/*STUDENS: Make sure to change this path to a folder you have access to!*/
x "cd S:\Documents\TEACHING\2024-2025\02 - Spring 2025\ST 430\lectures\images";

/*set my ST430 library for accessing class data*/
libname st430 "L:\st430\data";

/*Set options for my program*/
ods listing image_dpi = 300; /*resolution of standalone graphics*/
ods noproctitle;             /*no need to tell me the names of the PROCs in the title*/
options nodate;              /*I don't need you to see when I reran code at 1am...*/

/*Set options for this specific graph*/
ods graphics / reset                         /*clear any prior options*/
               width = 4in                   /*set graph width to 4 inches*/
               imagename = "AdSalesScatter"  /*set the file name*/
;
proc sgplot data = st430.AdSalesRev /*data set to plot*/
            noborder                /*remove the graph border*/
  ;
  scatter x = ad y = rev; /*request a scatter plot and identify variables to plot*/

  /*set attributes for my axes*/
  xaxis label = "Advertising Expenditure" values = (0 to 5);
  yaxis label = "Sales Revenue" values = (0 to 5);
run;

ods graphics / reset width = 4in imagename = "Cand1";
proc sgplot data = st430.AdSalesRev noborder
            noautolegend /*suppress any automatic legend*/
  ;
  scatter x = ad y = rev;

  /*add a line with a point and a slope*/
  lineparm x=0 y =-1 slope=1 / lineattrs = (color=red);

  xaxis label = "Advertising Expenditure" values = (0 to 5);
  yaxis label = "Sales Revenue" values = (0 to 5);
run;

ods graphics / reset width = 4in imagename = "Cand2";
proc sgplot data = st430.AdSalesRev noborder noautolegend;
  scatter x = ad y = rev;
  lineparm x=0 y =-.1 slope=.7 / lineattrs = (color=red);

  xaxis label = "Advertising Expenditure" values = (0 to 5);
  yaxis label = "Sales Revenue" values = (0 to 5);
run;

ods graphics / reset width = 4in imagename = "AdSalesReg";
proc sgplot data = st430.AdSalesRev noborder noautolegend;
  reg x=ad y = rev;
  xaxis label = "Advertising Expenditure" values = (0 to 5);
  yaxis label = "Sales Revenue" values = (0 to 5);
run;


ods pdf file="SASoutputSales.pdf" /*start (and name) a PDF file for output*/
        dpi = 300                 /*control resolution of output in the file*/
;
ods rtf file="SASoutputSales.rtf" /*start (and name) a RTF file for output*/
        dpi = 300                 /*control resolution of output in the file*/
;
ods graphics / reset width = 6in;
title 'SLR Fit for Advertising Sales Data in ST 430';
*ods select parameterestimates; /*Could use this to restrict down to a particular table*/
proc reg data = st430.AdSalesRev plots=all; /*REG is the most basic modelling procedure*/
    SLR: model rev = ad;          /*MODEL allows you to specify a single regression model*/
  run;                            /*REG supports RUN-groups, so you can carry out multiple
                                    anlayses in a single step. Each analysis set is executed
                                    with a RUN statement and a QUIT statement is used as the
                                    step boundary for the procedure.*/
quit;
ods rtf close; /*stop sending output to the RTF file*/
ods pdf close; /*stop sending output to the PDF file*/

quit;
